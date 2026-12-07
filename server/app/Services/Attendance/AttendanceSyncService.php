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
        $keys = ['schema_version', 'idempotency_key', 'client_attendance_id', 'business_membership_id', 'business_location_id', 'timezone_at_event', 'work_date', 'operation', 'reported_at', 'source', 'requires_review'];
        if (count($input) !== count($keys) || array_diff($keys, array_keys($input))) {
            throw new InvalidArgumentException('Unexpected event fields.');
        }
        if ($input['schema_version'] !== 1 || $input['source'] !== 'kiosk' || $input['requires_review'] !== true) {
            throw new InvalidArgumentException('Invalid offline event envelope.');
        }
        $e = [];
        foreach ($keys as $key) {
            if (! in_array($key, ['schema_version', 'requires_review'], true) && ! is_string($input[$key])) {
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
        if (! in_array($e['timezone_at_event'], DateTimeZone::listIdentifiers(DateTimeZone::ALL_WITH_BC), true)) {
            throw new InvalidArgumentException('Invalid event timezone.');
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

    private function authorize(string $actor, string $business, string $member): void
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
        $m = DB::table('business_memberships')->where('id', $member)->where('business_id', $business)->where('status', 'active')->lockForUpdate()->first();
        if (! $m || ! DB::table('users')->where('id', $m->user_id)->where('status', 'active')->exists()) {
            throw new AuthorizationException('Attendance access denied.');
        }
    }

    private function location(string $business, array $e): void
    {
        $locations = DB::table('business_locations')->where('business_id', $business)->where('status', 'active')->where('is_primary', true)->whereNull('deleted_at')->lockForUpdate()->get();
        if ($locations->count() !== 1 || $locations->first()->id !== $e['business_location_id'] || $locations->first()->timezone !== $e['timezone_at_event']) {
            throw new DomainException('Attendance location or timezone conflict.');
        }
    }

    private function checkShift(array $e): void
    {
        // Re-evaluate the dated schedule on the server. Compare civil wall time, matching the current Dart calendar.
        $local = (new DateTimeImmutable($e['reported_at']))->setTimezone(new DateTimeZone($e['timezone_at_event']));
        $wall = $local->format('Y-m-d H:i:s');
        $civil = new DateTimeImmutable($local->format('Y-m-d'), new DateTimeZone('UTC'));
        $matched = [];
        foreach ([$civil, $civil->modify('-1 day')] as $date) {
            $day = $date->format('Y-m-d');
            $rows = DB::table('employee_work_schedules')->where('business_membership_id', $e['business_membership_id'])->where('business_location_id', $e['business_location_id'])->where('day_of_week', (int) $date->format('N'))->where('effective_from', '<=', $day)->where(fn ($q) => $q->whereNull('effective_to')->orWhere('effective_to', '>=', $day))->get();
            if ($rows->count() > 1) {
                throw new DomainException('Ambiguous schedule versions.');
            }
            foreach ($rows as $s) {
                if ($s->is_rest_day) {
                    continue;
                }
                $end = $date->modify('+'.(int) $s->end_day_offset.' day')->format('Y-m-d').' '.$s->ends_at;
                if ($wall >= $day.' '.$s->starts_at && $wall < $end) {
                    $matched[] = $day;
                }
            }
        }
        if ($matched !== [$e['work_date']]) {
            throw new DomainException('Work date or schedule conflict.');
        }
        if (DB::table('employee_leaves')->where('business_membership_id', $e['business_membership_id'])->whereNull('deleted_at')->where('starts_on', '<=', $e['work_date'])->where('ends_on', '>=', $e['work_date'])->exists()) {
            throw new DomainException('Attendance conflicts with leave.');
        }
    }

    private function receipt(string $actor, string $business, string $key): ?stdClass
    {
        return DB::table('attendance_sync_receipts')->where('business_id', $business)->where('actor_user_id', $actor)->where('idempotency_key', $key)->first();
    }

    private function result(stdClass $r, bool $replayed): array
    {
        return ['idempotency_key' => $r->idempotency_key, 'client_attendance_id' => $r->client_attendance_id, 'operation' => $r->operation, 'server_attendance_id' => $r->attendance_record_id, 'accepted_version' => (int) $r->accepted_version, 'accepted_at' => (new DateTimeImmutable($r->accepted_at))->setTimezone(new DateTimeZone('UTC'))->format('Y-m-d\TH:i:s\Z'), 'replayed' => $replayed];
    }

    public function accept(string $actor, string $business, array $input): array
    {
        $this->uuid($actor);
        $this->uuid($business);
        $e = $this->event($input);
        $hash = hash('sha256', json_encode($e, JSON_THROW_ON_ERROR | JSON_UNESCAPED_SLASHES));

        return DB::transaction(function () use ($actor, $business, $e, $hash): array {
            $this->authorize($actor, $business, $e['business_membership_id']);
            $existing = $this->receipt($actor, $business, $e['idempotency_key']);
            if ($existing) {
                if (! hash_equals($existing->payload_sha256, $hash)) {
                    throw new DomainException('Idempotency payload conflict.');
                }

                return $this->result($existing, true);
            }
            $this->location($business, $e);
            $now = CarbonImmutable::now('UTC')->startOfSecond();
            $reported = new DateTimeImmutable($e['reported_at']);
            if ($reported > $now) {
                throw new DomainException('Reported time is in the future.');
            }
            $stamp = $now->format('Y-m-d\TH:i:s\Z');
            $member = $e['business_membership_id'];
            $date = $e['work_date'];
            $row = DB::table('attendance_records')->where('business_membership_id', $member)->where('work_date', $date)->lockForUpdate()->first();
            if ($e['operation'] === 'check_in') {
                if ($row) {
                    throw new DomainException('Attendance already exists for this work date.');
                }
                $this->checkShift($e);
                $id = (string) Str::uuid();
                $version = 1;
                DB::table('attendance_records')->insert(['id' => $id, 'business_membership_id' => $member, 'business_location_id' => $e['business_location_id'], 'work_date' => $date, 'timezone_at_event' => $e['timezone_at_event'], 'check_in_source' => 'kiosk', 'check_in_reported_at' => $e['reported_at'], 'check_in_received_at' => $stamp, 'check_in_time_trusted' => false, 'check_in_approval_status' => 'pending', 'requires_review' => true, 'recorded_by_user_id' => $actor, 'version' => $version, 'created_at' => $stamp, 'updated_at' => $stamp]);
            } else {
                $first = $this->receipt($actor, $business, 'attendance:check_in:'.$e['client_attendance_id']);
                if (! $first || ! $row || $first->attendance_record_id !== $row->id) {
                    throw new DomainException('Accepted check-in dependency required.');
                }
                if ($row->business_location_id !== $e['business_location_id'] || $row->timezone_at_event !== $e['timezone_at_event'] || $row->check_out_source !== null || ! $row->check_in_reported_at || $reported <= new DateTimeImmutable($row->check_in_reported_at)) {
                    throw new DomainException('Checkout evidence conflict.');
                }
                $id = $row->id;
                $version = (int) $row->version + 1;
                DB::table('attendance_records')->where('id', $id)->update(['check_out_source' => 'kiosk', 'check_out_reported_at' => $e['reported_at'], 'check_out_received_at' => $stamp, 'check_out_time_trusted' => false, 'check_out_approval_status' => 'pending', 'requires_review' => true, 'version' => $version, 'updated_at' => $stamp]);
            }
            DB::table('attendance_sync_receipts')->insert(['business_id' => $business, 'actor_user_id' => $actor, 'idempotency_key' => $e['idempotency_key'], 'client_attendance_id' => $e['client_attendance_id'], 'operation' => $e['operation'], 'payload_sha256' => $hash, 'attendance_record_id' => $id, 'accepted_version' => $version, 'accepted_at' => $stamp]);

            return $this->result($this->receipt($actor, $business, $e['idempotency_key']), false);
        });
    }
}
