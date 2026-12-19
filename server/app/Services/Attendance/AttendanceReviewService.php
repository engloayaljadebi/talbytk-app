<?php

declare(strict_types=1);

namespace App\Services\Attendance;

use Carbon\CarbonImmutable;
use DateTimeImmutable;
use DateTimeZone;
use DomainException;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Support\Facades\DB;
use InvalidArgumentException;
use stdClass;

/** Administrative decisions on accepted offline evidence, never on raw PIN data. */
final class AttendanceReviewService
{
    private function roles(string $membership): array
    {
        return DB::table('membership_roles')->join('business_roles', 'business_roles.code', '=', 'membership_roles.role_code')
            ->where('membership_roles.membership_id', $membership)->where('business_roles.is_active', true)->pluck('business_roles.code')->all();
    }

    private function record(string $actor, string $business, string $id): stdClass
    {
        // Same business-first lock order as AttendanceSyncService.
        if (! DB::table('businesses')->where('id', $business)->where('status', 'active')->whereNull('deleted_at')->lockForUpdate()->first()) {
            throw new AuthorizationException('Attendance review denied.');
        }
        $a = DB::table('business_memberships')->where('business_id', $business)->where('user_id', $actor)->where('status', 'active')->lockForUpdate()->first();
        if (! $a || ! DB::table('users')->where('id', $actor)->where('status', 'active')->exists()) {
            throw new AuthorizationException('Attendance review denied.');
        }
        $roles = $this->roles($a->id);
        if (! array_intersect($roles, ['owner', 'manager'])) {
            throw new AuthorizationException('Attendance review denied.');
        }
        $row = DB::table('attendance_records')->where('id', $id)->first();
        if (! $row) {
            throw new AuthorizationException('Attendance review denied.');
        }
        // Historical inactive employee memberships remain reviewable within their own business.
        $target = DB::table('business_memberships')->where('id', $row->business_membership_id)->where('business_id', $business)->lockForUpdate()->first();
        if (! $target || $target->user_id === $actor || ! DB::table('business_locations')->where('id', $row->business_location_id)->where('business_id', $business)->exists()) {
            throw new AuthorizationException('Attendance review denied.');
        }
        if (! in_array('owner', $roles, true) && array_intersect($this->roles($target->id), ['owner', 'manager'])) {
            throw new AuthorizationException('Attendance review denied.');
        }
        $locked = DB::table('attendance_records')->where('id', $id)->lockForUpdate()->first();
        if (! $locked || $locked->business_membership_id !== $row->business_membership_id || $locked->business_location_id !== $row->business_location_id) {
            throw new DomainException('Attendance changed concurrently.');
        }

        return $locked;
    }

    private function instant(string $value): DateTimeImmutable
    {
        if (! preg_match('/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}Z$/D', $value)) {
            throw new InvalidArgumentException('Expected UTC timestamp with whole seconds.');
        }
        $t = DateTimeImmutable::createFromFormat('!Y-m-d\TH:i:s\Z', $value, new DateTimeZone('UTC'));
        if (! $t || $t->format('Y-m-d\TH:i:s\Z') !== $value) {
            throw new InvalidArgumentException('Invalid timestamp.');
        }

        return $t;
    }

    public function decide(string $actor, string $business, string $id, string $event, string $decision, int $expectedVersion, ?string $reason = null, ?string $officialAt = null): array
    {
        foreach ([$actor, $business, $id] as $uuid) {
            if (! preg_match('/^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/D', $uuid)) {
                throw new InvalidArgumentException('Invalid UUID.');
            }
        }
        if (! in_array($event, ['check_in', 'check_out'], true) || ! in_array($decision, ['approve', 'reject', 'correct'], true) || $expectedVersion < 1) {
            throw new InvalidArgumentException('Invalid review operation.');
        }
        if ($reason !== null) {
            $reason = trim($reason);
            if ($reason === '' || mb_strlen($reason) > 500 || preg_match('/[\x00-\x1F\x7F]/u', $reason)) {
                throw new InvalidArgumentException('Invalid review reason.');
            }
        }
        if ($decision !== 'approve' && $reason === null) {
            throw new InvalidArgumentException('Reason required.');
        }
        if (($decision === 'correct') !== ($officialAt !== null)) {
            throw new InvalidArgumentException('Correction timestamp required only for correction.');
        }
        $corrected = $officialAt === null ? null : $this->instant($officialAt);

        return DB::transaction(function () use ($actor, $business, $id, $event, $decision, $expectedVersion, $reason, $corrected): array {
            $r = $this->record($actor, $business, $id);
            if ((int) $r->version !== $expectedVersion) {
                throw new DomainException('Stale attendance version.');
            }
            $p = $event.'_';
            if ($r->{$p.'source'} !== 'kiosk' || ! $r->{$p.'reported_at'} || ! $r->{$p.'received_at'} || ! $r->timezone_at_event
                || ($r->{$p.'time_trusted'} && $decision !== 'correct')) {
                throw new DomainException('No eligible offline event.');
            }
            $status = $r->{$p.'approval_status'};
            $now = CarbonImmutable::now('UTC')->startOfSecond();
            $stamp = $now->format('Y-m-d\TH:i:s\Z');
            $reported = new DateTimeImmutable($r->{$p.'reported_at'});
            if ($decision === 'correct') {
                if ($status !== 'approved' || ! $r->{$p.'at'}) {
                    throw new DomainException('Only an approved event can be corrected.');
                }
                $tz = new DateTimeZone($r->timezone_at_event);
                if ($corrected > $now || $corrected->setTimezone($tz)->format('Y-m-d') !== $reported->setTimezone($tz)->format('Y-m-d')) {
                    throw new DomainException('Correction outside original local day or in future.');
                }
                if ($corrected == new DateTimeImmutable($r->{$p.'at'})) {
                    throw new DomainException('No time change.');
                }
                $at = $corrected;
                $changes = [$p.'at' => $at->format('Y-m-d\TH:i:sP'), 'corrected_by_user_id' => $actor, 'correction_reason' => $reason, 'corrected_at' => $stamp];
            } else {
                if ($status !== 'pending' || $r->{$p.'at'} !== null) {
                    throw new DomainException('Event already decided or legacy official time exists.');
                }
                $at = $decision === 'approve' ? $reported : null;
                if ($at && $at > $now) {
                    throw new DomainException('Future event cannot be approved.');
                }
                $status = $decision === 'approve' ? 'approved' : 'rejected';
                $changes = [$p.'approval_status' => $status, $p.'approved_by_user_id' => $actor, $p.'approved_at' => $stamp, $p.'approval_reason' => $reason, $p.'at' => $at?->format('Y-m-d\TH:i:sP')];
            }
            $in = $event === 'check_in' ? $at : ($r->check_in_at ? new DateTimeImmutable($r->check_in_at) : null);
            $out = $event === 'check_out' ? $at : ($r->check_out_at ? new DateTimeImmutable($r->check_out_at) : null);
            $inStatus = $event === 'check_in' ? $status : $r->check_in_approval_status;
            $outStatus = $event === 'check_out' ? $status : $r->check_out_approval_status;
            if ($out !== null && ($in === null || $inStatus !== 'approved' || $out <= $in)) {
                throw new DomainException('Official checkout requires an earlier approved check-in.');
            }
            $review = $inStatus === 'pending' || ($r->check_out_source !== null && $outStatus === 'pending');
            $version = $expectedVersion + 1;
            DB::table('attendance_records')->where('id', $id)->where('version', $expectedVersion)->update($changes + ['requires_review' => $review, 'version' => $version, 'updated_at' => $stamp]);

            return ['server_attendance_id' => $id, 'version' => $version, 'check_in_approval_status' => $inStatus, 'check_out_approval_status' => $outStatus, 'requires_review' => $review];
        });
    }
}
