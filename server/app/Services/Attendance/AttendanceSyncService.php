<?php

declare(strict_types=1);

namespace App\Services\Attendance;

use Carbon\CarbonImmutable;
use DateTimeImmutable;
use DateTimeZone;
use DomainException;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use InvalidArgumentException;
use stdClass;

/** Internal offline ingestion. Neither the actor nor the business comes from the event body. */
final class AttendanceSyncService
{
    private function uuid(string $id): string
    {
        if (! preg_match('/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/D', $id)) {
            throw new InvalidArgumentException('Invalid canonical UUID.');
        }

        return $id;
    }

    private function event(array $input): array
    {
        $keys = ['schema_version', 'idempotency_key', 'client_attendance_id', 'business_membership_id', 'business_location_id', 'timezone_at_event', 'work_date', 'operation', 'reported_at', 'source'];
        $legacyKeys = [...$keys, 'requires_review'];
        $legacy = count($input) === count($legacyKeys)
            && ! array_diff($legacyKeys, array_keys($input))
            && $input['requires_review'] === true;
        if ((! $legacy && count($input) !== count($keys)) || array_diff($keys, array_keys($input)) || array_diff(array_keys($input), $legacy ? $legacyKeys : $keys)) {
            throw new InvalidArgumentException('Unexpected event fields.');
        }
        if ($input['schema_version'] !== 1 || $input['source'] !== 'kiosk') {
            throw new InvalidArgumentException('Invalid offline event envelope.');
        }
        $e = [];
        foreach ($keys as $key) {
            if ($key !== 'schema_version' && ! is_string($input[$key])) {
                throw new InvalidArgumentException('Invalid event field type.');
            }
            $e[$key] = $input[$key];
        }
        foreach (['client_attendance_id', 'business_membership_id', 'business_location_id'] as $key) {
            $this->uuid($e[$key]);
        }
        if (! in_array($e['operation'], ['check_in', 'check_out'], true) || $e['idempotency_key'] !== 'attendance:'.$e['operation'].':'.$e['client_attendance_id']) {
            throw new InvalidArgumentException('Invalid event key.');
        }
        $d = DateTimeImmutable::createFromFormat('!Y-m-d', $e['work_date'], new DateTimeZone('UTC'));
        if (! $d || $d->format('Y-m-d') !== $e['work_date'] || ! preg_match('/^[1-9][0-9]{3}-[0-9]{2}-[0-9]{2}$/D', $e['work_date'])) {
            throw new InvalidArgumentException('Invalid work date.');
        }
        if ($e['timezone_at_event'] === '' || trim($e['timezone_at_event']) !== $e['timezone_at_event'] || strlen($e['timezone_at_event']) > 64) {
            throw new InvalidArgumentException('Invalid event timezone snapshot.');
        }
        // Drift stores attendance event times at second precision; do not silently round evidence.
        if (! preg_match('/^[1-9][0-9]{3}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}(?:\.0{3}(?:0{3})?)?Z$/D', $e['reported_at'])) {
            throw new InvalidArgumentException('Expected UTC timestamp at second precision.');
        }
        $base = substr($e['reported_at'], 0, 19);
        $t = DateTimeImmutable::createFromFormat('!Y-m-d\TH:i:s', $base, new DateTimeZone('UTC'));
        if (! $t || $t->format('Y-m-d\TH:i:s') !== $base) {
            throw new InvalidArgumentException('Invalid reported time.');
        }
        $e['reported_at'] = $base.'Z';

        return $e;
    }

    private function authorize(string $actor, string $business, string $member, string $location): void
    {
        // Serialize with PIN/calendar writers that use the same business lock.
        if (! DB::table('businesses')->where('id', $business)->where('status', 'active')->whereNull('deleted_at')->lockForUpdate()->first()) {
            throw new AuthorizationException('Attendance access denied.');
        }
        $a = DB::table('business_memberships')->where('business_id', $business)->where('user_id', $actor)->where('status', 'active')->lockForUpdate()->first();
        if (! $a || ! DB::table('users')->where('id', $actor)->where('status', 'active')->exists()) {
            throw new AuthorizationException('Attendance access denied.');
        }
        $roles = DB::table('membership_roles')->join('business_roles', 'business_roles.code', '=', 'membership_roles.role_code')->where('membership_roles.membership_id', $a->id)->where('business_roles.is_active', true)->pluck('business_roles.code')->all();
        if (! array_intersect($roles, ['owner', 'manager'])) {
            throw new AuthorizationException('Attendance access denied.');
        }
        // Historical events may arrive after an employee or location is inactive.
        // Preserve the business relationship, but do not re-evaluate its current
        // operational status.
        $m = DB::table('business_memberships')->where('id', $member)->where('business_id', $business)->lockForUpdate()->first();
        $l = DB::table('business_locations')->where('id', $location)->where('business_id', $business)->lockForUpdate()->first();
        if (! $m || ! $l) {
            throw new AuthorizationException('Attendance access denied.');
        }
    }

    /**
     * Resolve a counterpart receipt within the same business and exact event scope.
     * Allows a unique match (same actor or cross-manager) and strictly rejects
     * any multi-candidate conflict so no ambiguous or partial link is created.
     */
    private function findCounterpartReceipt(
        string $business,
        array $event,
        string $operation,
        bool $linkedOnly,
    ): ?stdClass {
        $query = DB::table('attendance_sync_receipts')
            ->where('business_id', $business)
            ->where('client_attendance_id', $event['client_attendance_id'])
            ->where('operation', $operation)
            ->where('business_membership_id', $event['business_membership_id'])
            ->where('business_location_id', $event['business_location_id'])
            ->where('timezone_at_event', $event['timezone_at_event'])
            ->where('work_date', $event['work_date']);

        if ($linkedOnly) {
            $query->whereNotNull('attendance_record_id');
        } else {
            $query->whereNull('attendance_record_id');
        }

        $candidates = $query->lockForUpdate()->get();

        if ($candidates->isEmpty()) {
            return null;
        }

        if ($candidates->count() === 1) {
            return $candidates->first();
        }

        throw new DomainException('Ambiguous attendance link.');
    }

    private function receipt(string $actor, string $business, string $key): ?stdClass
    {
        return DB::table('attendance_sync_receipts')->where('business_id', $business)->where('actor_user_id', $actor)->where('idempotency_key', $key)->first();
    }

    private function result(stdClass $r, bool $replayed): array
    {
        return [
            'idempotency_key' => $r->idempotency_key,
            'client_attendance_id' => $r->client_attendance_id,
            'operation' => $r->operation,
            'sequence' => (int) $r->sequence,
            'server_event_id' => $r->server_event_id,
            'payload_sha256' => $r->payload_sha256,
            'server_attendance_id' => $r->server_attendance_id_at_accept,
            'accepted_version' => (int) $r->accepted_version,
            'accepted_at' => (new DateTimeImmutable($r->accepted_at))
                ->setTimezone(new DateTimeZone('UTC'))
                ->format('Y-m-d\TH:i:s\Z'),
            'replayed' => $replayed,
        ];
    }

    public function accept(string $actor, string $business, array $input): array
    {
        $this->uuid($actor);
        $this->uuid($business);
        $e = $this->event($input);
        $hash = hash('sha256', json_encode($e, JSON_THROW_ON_ERROR | JSON_UNESCAPED_SLASHES));
        $legacy = $e + ['requires_review' => true];
        $legacyHash = hash('sha256', json_encode($legacy, JSON_THROW_ON_ERROR | JSON_UNESCAPED_SLASHES));

        return DB::transaction(function () use ($actor, $business, $e, $hash, $legacyHash): array {
            $this->authorize($actor, $business, $e['business_membership_id'], $e['business_location_id']);
            $existing = $this->receipt($actor, $business, $e['idempotency_key']);
            if ($existing) {
                if (! hash_equals($existing->payload_sha256, $hash)
                    && ! hash_equals($existing->payload_sha256, $legacyHash)) {
                    throw new DomainException('Idempotency payload conflict.');
                }

                return $this->result($existing, true);
            }

            $now = CarbonImmutable::now('UTC')->startOfSecond();
            $reported = new DateTimeImmutable($e['reported_at']);
            $stamp = $now->format('Y-m-d\TH:i:s\Z');
            $recordId = null;
            $version = 1;
            $orphanCheckout = null;

            if ($e['operation'] === 'check_in') {
                $row = DB::table('attendance_records')
                    ->where('business_membership_id', $e['business_membership_id'])
                    ->whereNull('check_out_at')
                    ->where('check_in_approval_status', '<>', 'rejected')
                    ->lockForUpdate()
                    ->first();

                if ($row) {
                    throw new DomainException('Attendance period is already open.');
                }

                if (! $row) {
                    $orphanCheckout = $this->findCounterpartReceipt(
                        business: $business,
                        event: $e,
                        operation: 'check_out',
                        linkedOnly: false,
                    );

                    $matchingCheckout = $orphanCheckout
                        && new DateTimeImmutable($orphanCheckout->reported_at) > $reported;

                    $recordId = (string) Str::uuid();
                    $version = $matchingCheckout ? 2 : 1;
                    $record = [
                        'id' => $recordId,
                        'business_membership_id' => $e['business_membership_id'],
                        'business_location_id' => $e['business_location_id'],
                        'work_date' => $e['work_date'],
                        'timezone_at_event' => $e['timezone_at_event'],
                        'check_in_at' => $e['reported_at'],
                        'check_in_reported_at' => $e['reported_at'],
                        'check_in_received_at' => $stamp,
                        'check_in_source' => $e['source'],
                        'check_in_time_trusted' => true,
                        'check_in_approval_status' => 'approved',
                        'check_in_approved_by_user_id' => $actor,
                        'check_in_approved_at' => $e['reported_at'],
                        'requires_review' => false,
                        'recorded_by_user_id' => $actor,
                        'version' => $version,
                        'created_at' => $stamp,
                        'updated_at' => $stamp,
                    ];
                    if ($matchingCheckout) {
                        $record += [
                            'check_out_at' => $orphanCheckout->reported_at,
                            'check_out_reported_at' => $orphanCheckout->reported_at,
                            'check_out_received_at' => $orphanCheckout->accepted_at,
                            'check_out_source' => $orphanCheckout->source,
                            'check_out_time_trusted' => true,
                            'check_out_approval_status' => 'approved',
                            'check_out_approved_by_user_id' => $orphanCheckout->actor_user_id,
                            'check_out_approved_at' => $orphanCheckout->reported_at,
                        ];
                    }
                    DB::table('attendance_records')->insert($record);

                    if ($matchingCheckout) {
                        DB::table('attendance_sync_receipts')
                            ->where('sequence', $orphanCheckout->sequence)
                            ->update(['attendance_record_id' => $recordId]);
                    }
                }
            } else {
                $checkIn = $this->findCounterpartReceipt(
                    business: $business,
                    event: $e,
                    operation: 'check_in',
                    linkedOnly: true,
                );
                if ($checkIn) {
                    $row = DB::table('attendance_records')
                        ->where('id', $checkIn->attendance_record_id)
                        ->lockForUpdate()
                        ->first();
                    $sameScope = $row
                        && $row->business_membership_id === $e['business_membership_id']
                        && $row->business_location_id === $e['business_location_id']
                        && $row->timezone_at_event === $e['timezone_at_event']
                        && $row->work_date === $e['work_date']
                        && $row->check_out_source === null
                        && new DateTimeImmutable($e['reported_at']) > new DateTimeImmutable($row->check_in_reported_at);
                    if ($sameScope) {
                        $recordId = $row->id;
                        $version = (int) $row->version + 1;
                        DB::table('attendance_records')
                            ->where('id', $recordId)
                            ->update([
                                'check_out_at' => $e['reported_at'],
                                'check_out_reported_at' => $e['reported_at'],
                                'check_out_received_at' => $stamp,
                                'check_out_source' => $e['source'],
                                'check_out_time_trusted' => true,
                                'check_out_approval_status' => 'approved',
                                'check_out_approved_by_user_id' => $actor,
                                'check_out_approved_at' => $e['reported_at'],
                                'requires_review' => false,
                                'version' => $version,
                                'updated_at' => $stamp,
                            ]);
                    }
                }
            }

            DB::table('attendance_sync_receipts')->insert([
                'business_id' => $business,
                'actor_user_id' => $actor,
                'idempotency_key' => $e['idempotency_key'],
                'client_attendance_id' => $e['client_attendance_id'],
                'operation' => $e['operation'],
                'payload_sha256' => $hash,
                'attendance_record_id' => $recordId,
                'accepted_version' => $version,
                'accepted_at' => $stamp,
                'business_membership_id' => $e['business_membership_id'],
                'business_location_id' => $e['business_location_id'],
                'timezone_at_event' => $e['timezone_at_event'],
                'work_date' => $e['work_date'],
                'reported_at' => $e['reported_at'],
                'source' => $e['source'],
                'server_attendance_id_at_accept' => $recordId,
            ]);

            $receipt = $this->receipt($actor, $business, $e['idempotency_key']);

            return $this->result($receipt, false);
        });
    }
}
