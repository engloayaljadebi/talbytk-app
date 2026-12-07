<?php

declare(strict_types=1);

namespace App\Services\Attendance;

use Carbon\CarbonImmutable;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Support\Facades\DB;
use InvalidArgumentException;
use SensitiveParameter;
use stdClass;

/** Internal service only. Actor ID must come from the authenticated server session. */
final class AttendancePinService
{
    public const MAX_ATTEMPTS = 5;

    public const LOCK_MINUTES = 15;

    public const OFFLINE_TTL_HOURS = 24;

    public function __construct(private readonly AttendancePinCodec $codec) {}

    /** All attendance PIN writers must use this service. Business lock serializes its writers. */
    private function target(string $actorId, string $businessId, string $membershipId, bool $changing): stdClass
    {
        $business = DB::table('businesses')->where('id', $businessId)
            ->where('status', 'active')->whereNull('deleted_at')->lockForUpdate()->first(['id']);
        $actor = DB::table('business_memberships')->where('business_id', $businessId)
            ->where('user_id', $actorId)->where('status', 'active')->lockForUpdate()->first(['id']);
        if (! $business || ! $actor || ! DB::table('users')->where('id', $actorId)->where('status', 'active')->exists()) {
            throw new AuthorizationException('Attendance access denied.');
        }
        $roles = DB::table('membership_roles')->join('business_roles', 'business_roles.code', '=', 'membership_roles.role_code')
            ->where('membership_roles.membership_id', $actor->id)->where('business_roles.is_active', true)
            ->pluck('business_roles.code')->all();
        $owner = in_array('owner', $roles, true);
        if (! $owner && ! in_array('manager', $roles, true)) {
            throw new AuthorizationException('Attendance access denied.');
        }
        $target = DB::table('business_memberships')->where('business_id', $businessId)
            ->where('id', $membershipId)->where('status', 'active')->lockForUpdate()->first();
        if (! $target || ! DB::table('users')->where('id', $target->user_id)->where('status', 'active')->exists()) {
            throw new AuthorizationException('Attendance access denied.');
        }
        // Managers may not reset or revoke credentials of elevated memberships.
        if ($changing && ! $owner && DB::table('membership_roles')->where('membership_id', $target->id)
            ->whereIn('role_code', ['owner', 'manager'])->exists()) {
            throw new AuthorizationException('Attendance access denied.');
        }

        return $target;
    }

    private function update(string $id, array $values): void
    {
        DB::table('business_memberships')->where('id', $id)->update($values + [
            'updated_at' => CarbonImmutable::now('UTC')->toIso8601String(),
        ]);
    }

    public function setPin(string $actorId, string $businessId, string $membershipId, #[SensitiveParameter] string $pin): int
    {
        if (! AttendancePinCodec::validPin($pin)) {
            throw new InvalidArgumentException('Invalid attendance PIN format.');
        }

        return DB::transaction(function () use ($actorId, $businessId, $membershipId, $pin): int {
            $target = $this->target($actorId, $businessId, $membershipId, true);
            $version = (int) $target->attendance_pin_version + 1;
            $this->update($membershipId, [
                'attendance_pin_hash' => $this->codec->hashForServer($membershipId, $pin),
                'attendance_pin_version' => $version,
                'attendance_pin_set_at' => CarbonImmutable::now('UTC')->toIso8601String(),
                'attendance_pin_failed_attempts' => 0,
                'attendance_pin_locked_until' => null,
            ]);

            return $version;
        });
    }

    public function revoke(string $actorId, string $businessId, string $membershipId): int
    {
        return DB::transaction(function () use ($actorId, $businessId, $membershipId): int {
            $target = $this->target($actorId, $businessId, $membershipId, true);
            $version = (int) $target->attendance_pin_version + 1;
            $this->update($membershipId, [
                'attendance_pin_hash' => null,
                'attendance_pin_set_at' => null,
                'attendance_pin_version' => $version,
                'attendance_pin_failed_attempts' => 0,
                'attendance_pin_locked_until' => null,
            ]);

            return $version;
        });
    }

    /** Null means denied. Return after committing failures; do not throw inside transaction for wrong PIN. */
    public function provision(string $actorId, string $businessId, string $membershipId, #[SensitiveParameter] string $pin): ?array
    {
        return DB::transaction(function () use ($actorId, $businessId, $membershipId, $pin): ?array {
            $target = $this->target($actorId, $businessId, $membershipId, false);
            $now = CarbonImmutable::now('UTC');
            if ((int) $target->attendance_pin_version < 1 || ! is_string($target->attendance_pin_hash)) {
                return null; // Legacy hashes require explicit reenrollment.
            }
            $locked = $target->attendance_pin_locked_until !== null
                ? CarbonImmutable::parse($target->attendance_pin_locked_until, 'UTC') : null;
            if ($locked !== null && $locked->greaterThan($now)) {
                return null;
            }
            $attempts = $locked !== null ? 0 : (int) $target->attendance_pin_failed_attempts;
            if ($attempts < 0 || $attempts >= self::MAX_ATTEMPTS) {
                return null; // Inconsistent state: fail closed.
            }
            if (! $this->codec->verifyServer($membershipId, $pin, $target->attendance_pin_hash)) {
                $attempts++;
                $this->update($membershipId, [
                    'attendance_pin_failed_attempts' => $attempts,
                    'attendance_pin_locked_until' => $attempts === self::MAX_ATTEMPTS
                        ? $now->addMinutes(self::LOCK_MINUTES)->toIso8601String() : null,
                ]);

                return null;
            }
            $material = $this->codec->newOfflineMaterial($pin);
            $issued = CarbonImmutable::now('UTC');
            $this->update($membershipId, [
                'attendance_pin_failed_attempts' => 0,
                'attendance_pin_locked_until' => null,
            ]);

            // Return only offline verifier material, never the server hash or PIN.
            // Client provisioning must validate scope/version and securely persist its own counters.
            return $material + [
                'schema' => 1,
                'owner_user_id' => $actorId,
                'business_id' => $businessId,
                'membership_id' => $membershipId,
                'pin_version' => (int) $target->attendance_pin_version,
                'issued_at_ms' => $issued->getTimestampMs(),
                'expires_at_ms' => $issued->addHours(self::OFFLINE_TTL_HOURS)->getTimestampMs(),
            ];
        });
    }
}
