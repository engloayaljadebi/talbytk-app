<?php

declare(strict_types=1);

namespace App\Services\Attendance;

use DateTimeZone;
use DomainException;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Support\Facades\DB;

/** Full, authoritative attendance context; no PIN material or punch history. */
final class AttendanceSnapshotService
{
    public function read(string $actorId, string $businessId): array
    {
        // One PostgreSQL statement: authorization and all rows share one MVCC snapshot.
        // Use the writer connection to avoid an authorization decision on a stale replica.
        $result = DB::selectOne(<<<'SQL'
            WITH actor AS (
                SELECT m.id, m.user_id, m.business_id
                FROM business_memberships m
                JOIN users u ON u.id = m.user_id AND u.status = 'active'
                JOIN businesses b ON b.id = m.business_id AND b.status = 'active' AND b.deleted_at IS NULL
                WHERE m.user_id = CAST(? AS uuid) AND m.business_id = CAST(? AS uuid)
                  AND m.status = 'active'
                  AND EXISTS (
                    SELECT 1 FROM membership_roles mr
                    JOIN business_roles r ON r.code = mr.role_code AND r.is_active
                    WHERE mr.membership_id = m.id AND r.code IN ('owner','manager')
                  )
            ), locations AS (
                SELECT l.id, l.business_id, l.name, l.timezone
                FROM business_locations l JOIN actor a ON a.business_id = l.business_id
                WHERE l.is_primary AND l.status = 'active' AND l.deleted_at IS NULL
            ), members AS (
                SELECT m.id, m.user_id, m.business_id, m.status, m.joined_at,
                       u.display_name, u.username,
                       m.attendance_pin_version,
                       (m.attendance_pin_hash IS NOT NULL AND m.attendance_pin_version > 0) AS pin_enrolled
                FROM business_memberships m JOIN actor a ON a.business_id = m.business_id
                JOIN users u ON u.id = m.user_id AND u.status = 'active'
                WHERE m.status = 'active'
            )
            SELECT CASE WHEN (SELECT count(*) FROM actor) = 1 THEN
                jsonb_build_object(
                    'schema_version', 1,
                    'complete', true,
                    'business_id', (SELECT business_id FROM actor),
                    'owner_user_id', (SELECT user_id FROM actor),
                    'actor_membership_id', (SELECT id FROM actor),
                    'generated_at', to_char(statement_timestamp() AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"'),
                    'expires_at', to_char((statement_timestamp() + interval '24 hours') AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"'),
                    'location_count', (SELECT count(*) FROM locations),
                    'location', (SELECT to_jsonb(l) FROM locations l LIMIT 1),
                    'memberships', COALESCE((SELECT jsonb_agg(jsonb_build_object(
                        'business_membership_id', m.id, 'user_id', m.user_id,
                        'business_id', m.business_id, 'status', m.status,
                        'display_name', m.display_name, 'username', m.username,
                        'joined_at', to_char(m.joined_at AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"'),
                        'attendance_pin_version', m.attendance_pin_version, 'pin_enrolled', m.pin_enrolled,
                        'role_codes', COALESCE((SELECT jsonb_agg(r.code ORDER BY r.code)
                            FROM membership_roles mr JOIN business_roles r ON r.code = mr.role_code AND r.is_active
                            WHERE mr.membership_id = m.id), '[]'::jsonb)
                    ) ORDER BY m.id) FROM members m), '[]'::jsonb),
                    'schedules', COALESCE((SELECT jsonb_agg(jsonb_build_object(
                        'id', s.id, 'business_membership_id', s.business_membership_id,
                        'business_location_id', s.business_location_id, 'day_of_week', s.day_of_week,
                        'is_rest_day', s.is_rest_day, 'starts_at', s.starts_at, 'ends_at', s.ends_at,
                        'end_day_offset', s.end_day_offset, 'effective_from', s.effective_from,
                        'effective_to', s.effective_to, 'version', s.version,
                        'created_at', to_char(s.created_at AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"'),
                        'updated_at', to_char(s.updated_at AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"')
                    ) ORDER BY s.id) FROM employee_work_schedules s JOIN members m ON m.id = s.business_membership_id
                    JOIN locations l ON l.id = s.business_location_id), '[]'::jsonb),
                    'leaves', COALESCE((SELECT jsonb_agg(jsonb_build_object(
                        'id', e.id, 'business_membership_id', e.business_membership_id,
                        'type', e.type, 'starts_on', e.starts_on, 'ends_on', e.ends_on,
                        'reason', e.reason, 'recorded_by_user_id', e.recorded_by_user_id, 'version', e.version,
                        'created_at', to_char(e.created_at AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"'),
                        'updated_at', to_char(e.updated_at AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"'),
                        'deleted_at', to_char(e.deleted_at AT TIME ZONE 'UTC', 'YYYY-MM-DD"T"HH24:MI:SS"Z"')
                    ) ORDER BY e.id) FROM employee_leaves e JOIN members m ON m.id = e.business_membership_id), '[]'::jsonb)
                ) ELSE NULL END AS snapshot
            SQL, [$actorId, $businessId], false);
        if ($result === null || $result->snapshot === null) {
            throw new AuthorizationException('Attendance access denied.');
        }
        $snapshot = json_decode($result->snapshot, true, 64, JSON_THROW_ON_ERROR);
        if ($snapshot['location_count'] !== 1) {
            throw new DomainException('Exactly one active primary attendance location required.');
        }
        $location = $snapshot['location'];
        if (! is_string($location['name']) || trim($location['name']) === '' || ! in_array($location['timezone'], DateTimeZone::listIdentifiers(DateTimeZone::ALL_WITH_BC), true)) {
            throw new DomainException('Invalid attendance location context.');
        }
        unset($snapshot['location_count']);

        // Never synthesize membership/location versions. Full replacement is required by the client.
        return $snapshot;
    }
}
