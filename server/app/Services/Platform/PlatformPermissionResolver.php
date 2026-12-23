<?php

declare(strict_types=1);

namespace App\Services\Platform;

use App\Models\User;
use Illuminate\Support\Facades\DB;

/**
 * Resolves effective platform-level permissions strictly from the database.
 *
 * Effective permissions = active role permissions ∪ active direct grants.
 * Never caches across revocations or account suspensions.
 * Completely isolated from business_roles and business_memberships.
 */
final class PlatformPermissionResolver
{
    public const SUPER_ADMIN_ROLE = 'platform_super_admin';

    public function isActiveUser(User $user): bool
    {
        return User::query()
            ->whereKey($user->getKey())
            ->where('status', 'active')
            ->exists();
    }

    public function hasPermission(User $user, string $permissionCode): bool
    {
        if (! $this->isActiveUser($user)) {
            return false;
        }

        $userId = (string) $user->getKey();

        $fromRole = DB::table('platform_role_assignments as pra')
            ->join('platform_roles as pr', 'pr.code', '=', 'pra.role_code')
            ->join('platform_role_permissions as prp', 'prp.role_code', '=', 'pr.code')
            ->where('pra.user_id', $userId)
            ->whereNull('pra.revoked_at')
            ->where('pr.is_active', true)
            ->where('prp.permission_code', $permissionCode)
            ->exists();

        if ($fromRole) {
            return true;
        }

        return DB::table('platform_permission_grants')
            ->where('user_id', $userId)
            ->where('permission_code', $permissionCode)
            ->whereNull('revoked_at')
            ->exists();
    }

    public function isSuperAdmin(User $user): bool
    {
        if (! $this->isActiveUser($user)) {
            return false;
        }

        return DB::table('platform_role_assignments as pra')
            ->join('platform_roles as pr', 'pr.code', '=', 'pra.role_code')
            ->where('pra.user_id', (string) $user->getKey())
            ->where('pra.role_code', self::SUPER_ADMIN_ROLE)
            ->whereNull('pra.revoked_at')
            ->where('pr.is_active', true)
            ->exists();
    }

    /** @return list<string> */
    public function permissionsFor(User $user): array
    {
        if (! $this->isActiveUser($user)) {
            return [];
        }

        $userId = (string) $user->getKey();

        $rolePermissions = DB::table('platform_role_assignments as pra')
            ->join('platform_roles as pr', 'pr.code', '=', 'pra.role_code')
            ->join('platform_role_permissions as prp', 'prp.role_code', '=', 'pr.code')
            ->where('pra.user_id', $userId)
            ->whereNull('pra.revoked_at')
            ->where('pr.is_active', true)
            ->pluck('prp.permission_code')
            ->all();

        $directGrants = DB::table('platform_permission_grants')
            ->where('user_id', $userId)
            ->whereNull('revoked_at')
            ->pluck('permission_code')
            ->all();

        return array_values(array_unique([...$rolePermissions, ...$directGrants]));
    }
}
