<?php

declare(strict_types=1);

namespace App\Services\Attendance;

use Carbon\CarbonImmutable;
use DateTimeImmutable;
use DateTimeZone;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Support\Facades\DB;
use InvalidArgumentException;

/** Keyset restore of the business-scoped attendance backup event ledger. */
final class AttendanceRestoreService
{
    private const PAGE_SIZE = 100;

    private function date(?string $value): ?string
    {
        if ($value === null) {
            return null;
        }
        $date = DateTimeImmutable::createFromFormat('!Y-m-d', $value, new DateTimeZone('UTC'));
        if (! $date || $date->format('Y-m-d') !== $value || ! preg_match('/^[1-9][0-9]{3}-[0-9]{2}-[0-9]{2}$/D', $value)) {
            throw new InvalidArgumentException('Invalid restore date.');
        }

        return $value;
    }

    private function authorize(string $actorId, string $businessId): void
    {
        $authorized = DB::table('business_memberships as m')
            ->join('users as u', 'u.id', '=', 'm.user_id')
            ->join('businesses as b', 'b.id', '=', 'm.business_id')
            ->where('m.user_id', $actorId)
            ->where('m.business_id', $businessId)
            ->where('m.status', 'active')
            ->where('u.status', 'active')
            ->where('b.status', 'active')
            ->whereNull('b.deleted_at')
            ->whereExists(function ($query): void {
                $query->selectRaw('1')
                    ->from('membership_roles as mr')
                    ->join('business_roles as r', 'r.code', '=', 'mr.role_code')
                    ->whereColumn('mr.membership_id', 'm.id')
                    ->where('r.is_active', true)
                    ->whereIn('r.code', ['owner', 'manager']);
            })
            ->exists();

        if (! $authorized) {
            throw new AuthorizationException('Attendance restore denied.');
        }
    }

    private function signingKey(): string
    {
        $key = (string) config('app.key');
        if (str_starts_with($key, 'base64:')) {
            $decoded = base64_decode(substr($key, 7), true);
            if ($decoded !== false) {
                return $decoded;
            }
        }

        return $key;
    }

    /**
     * @return array{after:int,snapshot:int}
     */
    private function decodeCursor(
        string $cursor,
        string $actorId,
        string $businessId,
        ?string $from,
        ?string $to,
    ): array {
        $parts = explode('.', $cursor);
        if (count($parts) !== 2) {
            throw new InvalidArgumentException('Invalid restore cursor.');
        }
        $encoded = $parts[0];
        $json = base64_decode(strtr($encoded, '-_', '+/').str_repeat('=', (4 - strlen($encoded) % 4) % 4), true);
        if ($json === false || ! hash_equals(hash_hmac('sha256', $encoded, $this->signingKey()), $parts[1])) {
            throw new InvalidArgumentException('Invalid restore cursor.');
        }
        $state = json_decode($json, true);
        if (! is_array($state)
            || ($state['actor'] ?? null) !== $actorId
            || ($state['business'] ?? null) !== $businessId
            || ($state['from'] ?? null) !== $from
            || ($state['to'] ?? null) !== $to
            || ! is_int($state['after'] ?? null)
            || ! is_int($state['snapshot'] ?? null)
            || $state['after'] < 0
            || $state['snapshot'] < $state['after']) {
            throw new InvalidArgumentException('Invalid restore cursor.');
        }

        return ['after' => $state['after'], 'snapshot' => $state['snapshot']];
    }

    private function encodeCursor(
        int $after,
        int $snapshot,
        string $actorId,
        string $businessId,
        ?string $from,
        ?string $to,
    ): string {
        $json = json_encode([
            'actor' => $actorId,
            'business' => $businessId,
            'from' => $from,
            'to' => $to,
            'after' => $after,
            'snapshot' => $snapshot,
        ], JSON_THROW_ON_ERROR | JSON_UNESCAPED_SLASHES);
        $encoded = rtrim(strtr(base64_encode($json), '+/', '-_'), '=');

        return $encoded.'.'.hash_hmac('sha256', $encoded, $this->signingKey());
    }

    private function instant(mixed $value): ?string
    {
        return $value === null
            ? null
            : CarbonImmutable::parse((string) $value)->utc()->format('Y-m-d\TH:i:s\Z');
    }

    private function record(array|object $row, iterable $receipts): array
    {
        $r = (array) $row;

        return [
            'server_attendance_id' => $r['id'],
            'business_membership_id' => $r['business_membership_id'],
            'business_location_id' => $r['business_location_id'],
            'work_date' => substr((string) $r['work_date'], 0, 10),
            'timezone_at_event' => $r['timezone_at_event'],
            'check_in_at' => $this->instant($r['check_in_at']),
            'check_in_reported_at' => $this->instant($r['check_in_reported_at']),
            'check_in_received_at' => $this->instant($r['check_in_received_at']),
            'check_in_approved_at' => $this->instant($r['check_in_approved_at']),
            'check_in_source' => $r['check_in_source'],
            'check_in_time_trusted' => (bool) $r['check_in_time_trusted'],
            'check_in_approval_status' => $r['check_in_approval_status'],
            'check_in_approved_by_user_id' => $r['check_in_approved_by_user_id'],
            'check_in_approval_reason' => $r['check_in_approval_reason'],
            'check_out_at' => $this->instant($r['check_out_at']),
            'check_out_reported_at' => $this->instant($r['check_out_reported_at']),
            'check_out_received_at' => $this->instant($r['check_out_received_at']),
            'check_out_approved_at' => $this->instant($r['check_out_approved_at']),
            'check_out_source' => $r['check_out_source'],
            'check_out_time_trusted' => (bool) $r['check_out_time_trusted'],
            'check_out_approval_status' => $r['check_out_approval_status'],
            'check_out_approved_by_user_id' => $r['check_out_approved_by_user_id'],
            'check_out_approval_reason' => $r['check_out_approval_reason'],
            'recorded_by_user_id' => $r['recorded_by_user_id'],
            'notes' => $r['notes'],
            'corrected_by_user_id' => $r['corrected_by_user_id'],
            'correction_reason' => $r['correction_reason'],
            'corrected_at' => $this->instant($r['corrected_at']),
            'requires_review' => (bool) $r['requires_review'],
            'version' => (int) $r['version'],
            'created_at' => $this->instant($r['created_at']),
            'updated_at' => $this->instant($r['updated_at']),
            'receipts' => collect($receipts)->map(fn (object $receipt): array => [
                'idempotency_key' => $receipt->idempotency_key,
                'client_attendance_id' => $receipt->client_attendance_id,
                'operation' => $receipt->operation,
                'accepted_version' => (int) $receipt->accepted_version,
                'accepted_at' => $this->instant($receipt->accepted_at),
            ])->all(),
        ];
    }

    public function read(
        string $actorId,
        string $businessId,
        ?string $fromWorkDate,
        ?string $toWorkDate,
        ?string $cursor,
    ): array {
        $from = $this->date($fromWorkDate);
        $to = $this->date($toWorkDate);
        if (($from === null) !== ($to === null) || ($from !== null && $to < $from)) {
            throw new InvalidArgumentException('Restore date filters must be a valid range.');
        }

        $this->authorize($actorId, $businessId);
        $state = $cursor === null
            ? null
            : $this->decodeCursor($cursor, $actorId, $businessId, $from, $to);
        $snapshot = $state['snapshot'] ?? (int) (DB::table('attendance_sync_receipts')
            ->where('business_id', $businessId)
            ->max('sequence') ?? 0);

        $query = DB::table('attendance_sync_receipts')
            ->where('business_id', $businessId)
            ->where('sequence', '<=', $snapshot)
            ->when($state !== null, fn ($q) => $q->where('sequence', '>', $state['after']))
            ->when($from !== null, fn ($q) => $q->whereBetween('work_date', [$from, $to]))
            ->orderBy('sequence')
            ->limit(self::PAGE_SIZE + 1);
        $rows = $query->get();
        $hasMore = $rows->count() > self::PAGE_SIZE;
        $events = $rows->take(self::PAGE_SIZE)->values();

        $recordIds = $events->pluck('attendance_record_id')->filter()->unique()->values();
        $recordRows = $recordIds->isEmpty()
            ? collect()
            : DB::table('attendance_records')
                ->whereIn('id', $recordIds)
                ->orderBy('work_date')
                ->orderBy('id')
                ->get()
                ->keyBy('id');
        $receiptsByRecord = $recordIds->isEmpty()
            ? collect()
            : DB::table('attendance_sync_receipts')
                ->where('business_id', $businessId)
                ->whereIn('attendance_record_id', $recordIds)
                ->orderBy('sequence')
                ->get()
                ->groupBy('attendance_record_id');
        $records = $recordRows->map(fn (object $row): array => $this->record(
            $row,
            $receiptsByRecord->get($row->id, collect()),
        ))->values()->all();
        $eventItems = $events->map(fn (object $r): array => [
            'sequence' => (int) $r->sequence,
            'server_event_id' => $r->server_event_id,
            'idempotency_key' => $r->idempotency_key,
            'client_attendance_id' => $r->client_attendance_id,
            'business_membership_id' => $r->business_membership_id,
            'business_location_id' => $r->business_location_id,
            'timezone_at_event' => $r->timezone_at_event,
            'work_date' => substr((string) $r->work_date, 0, 10),
            'operation' => $r->operation,
            'reported_at' => $this->instant($r->reported_at),
            'source' => $r->source,
            'payload_sha256' => $r->payload_sha256,
            'accepted_version' => (int) $r->accepted_version,
            'accepted_at' => $this->instant($r->accepted_at),
            'server_attendance_id_at_accept' => $r->server_attendance_id_at_accept,
            'attendance_record_id' => $r->attendance_record_id,
        ])->all();

        $lastSequence = $events->isEmpty()
            ? ($state['after'] ?? 0)
            : (int) $events->last()->sequence;

        return [
            'schema_version' => 1,
            'complete' => true,
            'business_id' => $businessId,
            'owner_user_id' => $actorId,
            'generated_at' => CarbonImmutable::now('UTC')->startOfSecond()->format('Y-m-d\TH:i:s\Z'),
            'from_work_date' => $from,
            'to_work_date' => $to,
            'page_size' => self::PAGE_SIZE,
            'has_more' => $hasMore,
            'next_cursor' => $hasMore
                ? $this->encodeCursor($lastSequence, $snapshot, $actorId, $businessId, $from, $to)
                : null,
            'events' => $eventItems,
            'records' => $records,
        ];
    }
}
