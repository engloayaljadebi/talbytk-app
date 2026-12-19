<?php

declare(strict_types=1);

namespace App\Services\Attendance;

use DateTimeImmutable;
use DateTimeZone;
use DomainException;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Support\Facades\DB;
use InvalidArgumentException;

/** Bounded, consistent history read. No mutation, PIN material or payload hashes. */
final class AttendanceHistoryService
{
    private function date(string $value): DateTimeImmutable
    {
        $date = DateTimeImmutable::createFromFormat('!Y-m-d', $value, new DateTimeZone('UTC'));
        if (! $date || $date->format('Y') === '0000' || $date->format('Y-m-d') !== $value || ! preg_match('/^[0-9]{4}-[0-9]{2}-[0-9]{2}$/D', $value)) {
            throw new InvalidArgumentException('Invalid work date.');
        }

        return $date;
    }

    public function read(string $actorId, string $businessId, string $from, string $to): array
    {
        $start = $this->date($from);
        $end = $this->date($to);
        if ($end < $start || $start->diff($end)->days > 30) {
            throw new InvalidArgumentException('History range must contain 1 to 31 days.');
        }
        $result = DB::selectOne(<<<'SQL'
            WITH actor AS (
                SELECT m.id, m.user_id, m.business_id
                FROM business_memberships m
                JOIN users u ON u.id = m.user_id AND u.status = 'active'
                JOIN businesses b ON b.id = m.business_id AND b.status = 'active' AND b.deleted_at IS NULL
                WHERE m.user_id = CAST(? AS uuid) AND m.business_id = CAST(? AS uuid)
                  AND m.status = 'active'
                  AND EXISTS (SELECT 1 FROM membership_roles mr
                    JOIN business_roles r ON r.code = mr.role_code AND r.is_active
                    WHERE mr.membership_id = m.id AND r.code IN ('owner','manager'))
            ), records AS (
                SELECT a.*
                FROM attendance_records a
                JOIN business_memberships m ON m.id = a.business_membership_id
                JOIN business_locations l ON l.id = a.business_location_id
                JOIN actor x ON x.business_id = m.business_id AND x.business_id = l.business_id
                WHERE a.work_date BETWEEN CAST(? AS date) AND CAST(? AS date)
                ORDER BY a.work_date, a.id
                LIMIT 5001
            )
            SELECT CASE WHEN (SELECT count(*) FROM actor) = 1 THEN
              jsonb_build_object(
                'schema_version', 1, 'complete', true,
                'business_id', (SELECT business_id FROM actor),
                'owner_user_id', (SELECT user_id FROM actor),
                'generated_at', to_char(statement_timestamp() AT TIME ZONE 'UTC','YYYY-MM-DD"T"HH24:MI:SS"Z"'),
                'record_count', (SELECT count(*) FROM records),
                'records', CASE WHEN (SELECT count(*) FROM records) <= 5000 THEN
                  COALESCE((SELECT jsonb_agg(jsonb_build_object(
                    'server_attendance_id', a.id,
                    'business_membership_id', a.business_membership_id,
                    'business_location_id', a.business_location_id,
                    'work_date', a.work_date, 'timezone_at_event', a.timezone_at_event,
                    'check_in_at', to_char(a.check_in_at AT TIME ZONE 'UTC','YYYY-MM-DD"T"HH24:MI:SS"Z"'),
                    'check_out_at', to_char(a.check_out_at AT TIME ZONE 'UTC','YYYY-MM-DD"T"HH24:MI:SS"Z"'),
                    'check_in_reported_at', to_char(a.check_in_reported_at AT TIME ZONE 'UTC','YYYY-MM-DD"T"HH24:MI:SS"Z"'),
                    'check_out_reported_at', to_char(a.check_out_reported_at AT TIME ZONE 'UTC','YYYY-MM-DD"T"HH24:MI:SS"Z"'),
                    'check_in_received_at', to_char(a.check_in_received_at AT TIME ZONE 'UTC','YYYY-MM-DD"T"HH24:MI:SS"Z"'),
                    'check_out_received_at', to_char(a.check_out_received_at AT TIME ZONE 'UTC','YYYY-MM-DD"T"HH24:MI:SS"Z"'),
                    'check_in_source', a.check_in_source, 'check_out_source', a.check_out_source,
                    'check_in_time_trusted', a.check_in_time_trusted, 'check_out_time_trusted', a.check_out_time_trusted,
                    'check_in_approval_status', a.check_in_approval_status, 'check_out_approval_status', a.check_out_approval_status,
                    'check_in_approved_by_user_id', a.check_in_approved_by_user_id,
                    'check_out_approved_by_user_id', a.check_out_approved_by_user_id,
                    'check_in_approved_at', to_char(a.check_in_approved_at AT TIME ZONE 'UTC','YYYY-MM-DD"T"HH24:MI:SS"Z"'),
                    'check_out_approved_at', to_char(a.check_out_approved_at AT TIME ZONE 'UTC','YYYY-MM-DD"T"HH24:MI:SS"Z"'),
                    'check_in_approval_reason', a.check_in_approval_reason, 'check_out_approval_reason', a.check_out_approval_reason,
                    'recorded_by_user_id', a.recorded_by_user_id, 'notes', a.notes,
                    'corrected_by_user_id', a.corrected_by_user_id, 'correction_reason', a.correction_reason,
                    'corrected_at', to_char(a.corrected_at AT TIME ZONE 'UTC','YYYY-MM-DD"T"HH24:MI:SS"Z"'),
                    'requires_review', a.requires_review, 'version', a.version,
                    'created_at', to_char(a.created_at AT TIME ZONE 'UTC','YYYY-MM-DD"T"HH24:MI:SS"Z"'),
                    'updated_at', to_char(a.updated_at AT TIME ZONE 'UTC','YYYY-MM-DD"T"HH24:MI:SS"Z"'),
                    'receipts', COALESCE((SELECT jsonb_agg(jsonb_build_object(
                        'sequence', r.sequence, 'server_event_id', r.server_event_id,
                        'payload_sha256', r.payload_sha256,
                        'idempotency_key', r.idempotency_key, 'client_attendance_id', r.client_attendance_id,
                        'operation', r.operation, 'accepted_version', r.accepted_version,
                        'accepted_at', to_char(r.accepted_at AT TIME ZONE 'UTC','YYYY-MM-DD"T"HH24:MI:SS"Z"')
                      ) ORDER BY r.operation) FROM attendance_sync_receipts r
                      JOIN actor x ON x.business_id = r.business_id AND x.user_id = r.actor_user_id
                      WHERE r.attendance_record_id = a.id), '[]'::jsonb)
                  ) ORDER BY a.work_date, a.id) FROM records a), '[]'::jsonb)
                  ELSE NULL END
              ) ELSE NULL END AS snapshot
            SQL, [$actorId, $businessId, $from, $to], false);
        if ($result === null || $result->snapshot === null) {
            throw new AuthorizationException('Attendance access denied.');
        }
        $snapshot = json_decode($result->snapshot, true, 64, JSON_THROW_ON_ERROR);
        if ($snapshot['record_count'] > 5000) {
            throw new DomainException('Attendance history too large; request a smaller work-date range.');
        }
        $snapshot['from_work_date'] = $from;
        $snapshot['to_work_date'] = $to;

        return $snapshot;
    }
}
