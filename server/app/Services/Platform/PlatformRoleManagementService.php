<?php

declare(strict_types=1);

namespace App\Services\Platform;

use App\Models\PlatformPermission;
use App\Models\PlatformPermissionGrant;
use App\Models\PlatformRole;
use App\Models\PlatformRoleAssignment;
use App\Models\User;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;
use Throwable;

/**
 * Centralized platform RBAC management service.
 *
 * Enforces:
 * - No self-escalation / self-revocation.
 * - Cannot grant roles or permissions the actor does not hold.
 * - Only platform_super_admin may manage platform_super_admin or sensitive permissions.
 * - Last active platform_super_admin cannot be revoked (serialized via advisory lock).
 * - Full append-only audit trail (succeeded inside tx, denied/failed outside tx).
 */
final class PlatformRoleManagementService
{
    private const ADVISORY_LOCK_NAMESPACE = 2302;

    private const ADVISORY_LOCK_KEY = 20261223;

    /** @var list<string> */
    private const SUPER_ADMIN_ONLY_PERMISSIONS = [
        'view_private_documents',
        'view_audit_logs',
        'manage_platform_admins',
    ];

    public function __construct(
        private readonly PlatformPermissionResolver $permissions,
        private readonly AdminAuditLogService $audit,
    ) {}

    public function assignRole(
        User $actor,
        User $target,
        string $roleCode,
        ?string $reason = null,
    ): PlatformRoleAssignment {
        try {
            return DB::transaction(function () use ($actor, $target, $roleCode, $reason): PlatformRoleAssignment {
                $this->acquireLock();
                $this->authorizeManager($actor);
                $this->preventSelfModification($actor, $target);

                $role = PlatformRole::query()
                    ->where('code', $roleCode)
                    ->where('is_active', true)
                    ->firstOrFail();

                if ($role->code === PlatformPermissionResolver::SUPER_ADMIN_ROLE && ! $this->permissions->isSuperAdmin($actor)) {
                    throw new AuthorizationException('فقط مدير المنصة الأعلى يمكنه منح دور مدير المنصة الأعلى.');
                }

                $this->assertActorCanGrantRolePermissions($actor, $role->code);

                $alreadyActive = PlatformRoleAssignment::query()
                    ->where('user_id', $target->id)
                    ->where('role_code', $role->code)
                    ->whereNull('revoked_at')
                    ->exists();

                if ($alreadyActive) {
                    throw ValidationException::withMessages([
                        'role_code' => 'هذا الدور مسند بالفعل للمستخدم.',
                    ]);
                }

                $assignment = PlatformRoleAssignment::query()->create([
                    'user_id' => $target->id,
                    'role_code' => $role->code,
                    'granted_by_user_id' => $actor->id,
                    'granted_at' => now(),
                    'grant_reason' => $reason !== null && trim($reason) !== '' ? trim($reason) : null,
                ]);

                $this->audit->record(
                    actor: $actor,
                    action: 'platform_role.assigned',
                    targetType: PlatformRoleAssignment::class,
                    targetId: (string) $assignment->id,
                    outcome: 'succeeded',
                    reason: $reason,
                    changes: ['after' => ['user_id' => (string) $target->id, 'role_code' => $role->code]],
                    allowedKeys: ['user_id', 'role_code'],
                );

                return $assignment;
            }, 3);
        } catch (AuthorizationException $exception) {
            $this->audit->recordOutsideTransaction($actor, 'platform_role.assigned', User::class, (string) $target->id, 'denied', $exception->getMessage());
            throw $exception;
        } catch (Throwable $exception) {
            $this->audit->recordOutsideTransaction($actor, 'platform_role.assigned', User::class, (string) $target->id, 'failed', $exception->getMessage());
            throw $exception;
        }
    }

    public function revokeRole(
        User $actor,
        PlatformRoleAssignment $assignment,
        string $reason,
    ): PlatformRoleAssignment {
        $trimmedReason = trim($reason);

        if ($trimmedReason === '') {
            throw ValidationException::withMessages([
                'reason' => 'سبب سحب الدور مطلوب.',
            ]);
        }

        try {
            return DB::transaction(function () use ($actor, $assignment, $trimmedReason): PlatformRoleAssignment {
                $this->acquireLock();
                $this->authorizeManager($actor);

                $locked = PlatformRoleAssignment::query()
                    ->whereKey($assignment->getKey())
                    ->lockForUpdate()
                    ->firstOrFail();

                if ($locked->revoked_at !== null) {
                    throw ValidationException::withMessages([
                        'role_code' => 'هذا الإسناد مسحوب بالفعل.',
                    ]);
                }

                if ((string) $locked->user_id === (string) $actor->id) {
                    throw new AuthorizationException('لا يمكن سحب الدور من نفسك.');
                }

                if ($locked->role_code === PlatformPermissionResolver::SUPER_ADMIN_ROLE) {
                    if (! $this->permissions->isSuperAdmin($actor)) {
                        throw new AuthorizationException('فقط مدير المنصة الأعلى يمكنه سحب دور مدير المنصة الأعلى.');
                    }

                    $this->assertNotLastActiveSuperAdmin();
                }

                $locked->update([
                    'revoked_by_user_id' => $actor->id,
                    'revoked_at' => now(),
                    'revoke_reason' => $trimmedReason,
                ]);

                $this->audit->record(
                    actor: $actor,
                    action: 'platform_role.revoked',
                    targetType: PlatformRoleAssignment::class,
                    targetId: (string) $locked->id,
                    outcome: 'succeeded',
                    reason: $trimmedReason,
                    changes: ['before' => ['revoked_at' => null, 'role_code' => $locked->role_code], 'after' => ['revoked_at' => $locked->revoked_at?->toIso8601String(), 'role_code' => $locked->role_code]],
                    allowedKeys: ['revoked_at', 'role_code'],
                );

                return $locked->refresh();
            }, 3);
        } catch (AuthorizationException $exception) {
            $this->audit->recordOutsideTransaction($actor, 'platform_role.revoked', PlatformRoleAssignment::class, (string) $assignment->id, 'denied', $exception->getMessage());
            throw $exception;
        } catch (Throwable $exception) {
            $this->audit->recordOutsideTransaction($actor, 'platform_role.revoked', PlatformRoleAssignment::class, (string) $assignment->id, 'failed', $exception->getMessage());
            throw $exception;
        }
    }

    public function grantPermission(
        User $actor,
        User $target,
        string $permissionCode,
        ?string $reason = null,
    ): PlatformPermissionGrant {
        try {
            return DB::transaction(function () use ($actor, $target, $permissionCode, $reason): PlatformPermissionGrant {
                $this->acquireLock();
                $this->authorizeManager($actor);
                $this->preventSelfModification($actor, $target);

                $permission = PlatformPermission::query()
                    ->where('code', $permissionCode)
                    ->firstOrFail();

                if (in_array($permission->code, self::SUPER_ADMIN_ONLY_PERMISSIONS, true) && ! $this->permissions->isSuperAdmin($actor)) {
                    throw new AuthorizationException('فقط مدير المنصة الأعلى يمكنه منح هذه الصلاحية الحساسة.');
                }

                if (! $this->permissions->hasPermission($actor, $permission->code)) {
                    throw new AuthorizationException('لا يمكنك منح صلاحية لا تمتلكها.');
                }

                $alreadyActive = PlatformPermissionGrant::query()
                    ->where('user_id', $target->id)
                    ->where('permission_code', $permission->code)
                    ->whereNull('revoked_at')
                    ->exists();

                if ($alreadyActive) {
                    throw ValidationException::withMessages([
                        'permission_code' => 'هذه الصلاحية ممنوحة بالفعل للمستخدم.',
                    ]);
                }

                $grant = PlatformPermissionGrant::query()->create([
                    'user_id' => $target->id,
                    'permission_code' => $permission->code,
                    'granted_by_user_id' => $actor->id,
                    'granted_at' => now(),
                    'grant_reason' => $reason !== null && trim($reason) !== '' ? trim($reason) : null,
                ]);

                $this->audit->record(
                    actor: $actor,
                    action: 'platform_permission.granted',
                    targetType: PlatformPermissionGrant::class,
                    targetId: (string) $grant->id,
                    outcome: 'succeeded',
                    reason: $reason,
                    changes: ['after' => ['user_id' => (string) $target->id, 'permission_code' => $permission->code]],
                    allowedKeys: ['user_id', 'permission_code'],
                );

                return $grant;
            }, 3);
        } catch (AuthorizationException $exception) {
            $this->audit->recordOutsideTransaction($actor, 'platform_permission.granted', User::class, (string) $target->id, 'denied', $exception->getMessage());
            throw $exception;
        } catch (Throwable $exception) {
            $this->audit->recordOutsideTransaction($actor, 'platform_permission.granted', User::class, (string) $target->id, 'failed', $exception->getMessage());
            throw $exception;
        }
    }

    public function revokePermission(
        User $actor,
        PlatformPermissionGrant $grant,
        string $reason,
    ): PlatformPermissionGrant {
        $trimmedReason = trim($reason);

        if ($trimmedReason === '') {
            throw ValidationException::withMessages([
                'reason' => 'سبب سحب الصلاحية مطلوب.',
            ]);
        }

        try {
            return DB::transaction(function () use ($actor, $grant, $trimmedReason): PlatformPermissionGrant {
                $this->acquireLock();
                $this->authorizeManager($actor);

                $locked = PlatformPermissionGrant::query()
                    ->whereKey($grant->getKey())
                    ->lockForUpdate()
                    ->firstOrFail();

                if ($locked->revoked_at !== null) {
                    throw ValidationException::withMessages([
                        'permission_code' => 'هذه المنحة مسحوبة بالفعل.',
                    ]);
                }

                if ((string) $locked->user_id === (string) $actor->id) {
                    throw new AuthorizationException('لا يمكن سحب صلاحية من نفسك.');
                }

                if (in_array($locked->permission_code, self::SUPER_ADMIN_ONLY_PERMISSIONS, true) && ! $this->permissions->isSuperAdmin($actor)) {
                    throw new AuthorizationException('فقط مدير المنصة الأعلى يمكنه سحب هذه الصلاحية الحساسة.');
                }

                $locked->update([
                    'revoked_by_user_id' => $actor->id,
                    'revoked_at' => now(),
                    'revoke_reason' => $trimmedReason,
                ]);

                $this->audit->record(
                    actor: $actor,
                    action: 'platform_permission.revoked',
                    targetType: PlatformPermissionGrant::class,
                    targetId: (string) $locked->id,
                    outcome: 'succeeded',
                    reason: $trimmedReason,
                    changes: ['before' => ['revoked_at' => null, 'permission_code' => $locked->permission_code], 'after' => ['revoked_at' => $locked->revoked_at?->toIso8601String(), 'permission_code' => $locked->permission_code]],
                    allowedKeys: ['revoked_at', 'permission_code'],
                );

                return $locked->refresh();
            }, 3);
        } catch (AuthorizationException $exception) {
            $this->audit->recordOutsideTransaction($actor, 'platform_permission.revoked', PlatformPermissionGrant::class, (string) $grant->id, 'denied', $exception->getMessage());
            throw $exception;
        } catch (Throwable $exception) {
            $this->audit->recordOutsideTransaction($actor, 'platform_permission.revoked', PlatformPermissionGrant::class, (string) $grant->id, 'failed', $exception->getMessage());
            throw $exception;
        }
    }

    public function countActiveSuperAdmins(): int
    {
        return DB::table('platform_role_assignments as pra')
            ->join('users as u', 'u.id', '=', 'pra.user_id')
            ->join('platform_roles as pr', 'pr.code', '=', 'pra.role_code')
            ->join('platform_role_permissions as prp', 'prp.role_code', '=', 'pr.code')
            ->where('pra.role_code', PlatformPermissionResolver::SUPER_ADMIN_ROLE)
            ->whereNull('pra.revoked_at')
            ->where('pr.is_active', true)
            ->where('u.status', 'active')
            ->whereNull('u.deleted_at')
            ->where('prp.permission_code', 'access_platform_panel')
            ->distinct()
            ->count('u.id');
    }

    /**
     * Reusable guard for any mutation that could remove the last active
     * platform_super_admin (role revocation, account suspension, panel access removal).
     * Must be invoked inside an active DB transaction after acquireSuperAdminLock().
     */
    public function assertNotLastActiveSuperAdmin(): void
    {
        if ($this->countActiveSuperAdmins() <= 1) {
            throw ValidationException::withMessages([
                'role_code' => 'لا يمكن سحب دور آخر مدير منصة أعلى نشط.',
            ]);
        }
    }

    public function acquireSuperAdminLock(): void
    {
        $this->acquireLock();
    }

    private function assertActorCanGrantRolePermissions(User $actor, string $roleCode): void
    {
        $rolePermissions = DB::table('platform_role_permissions')
            ->where('role_code', $roleCode)
            ->pluck('permission_code')
            ->all();

        $actorIsSuperAdmin = $this->permissions->isSuperAdmin($actor);

        foreach ($rolePermissions as $permissionCode) {
            if (in_array($permissionCode, self::SUPER_ADMIN_ONLY_PERMISSIONS, true) && ! $actorIsSuperAdmin) {
                throw new AuthorizationException('لا يمكنك إسناد دور يحتوي صلاحيات حساسة محصورة بمدير المنصة الأعلى.');
            }

            if (! $this->permissions->hasPermission($actor, (string) $permissionCode)) {
                throw new AuthorizationException('لا يمكنك إسناد دور يحتوي صلاحيات لا تمتلكها.');
            }
        }
    }

    private function authorizeManager(User $actor): void
    {
        if (! $this->permissions->hasPermission($actor, 'manage_platform_admins')) {
            throw new AuthorizationException('لا تملك صلاحية إدارة مسؤولي المنصة.');
        }
    }

    private function preventSelfModification(User $actor, User $target): void
    {
        if ((string) $actor->getKey() === (string) $target->getKey()) {
            throw new AuthorizationException('لا يمكن تعديل أدوارك أو صلاحياتك بنفسك.');
        }
    }

    private function acquireLock(): void
    {
        DB::select('SELECT pg_advisory_xact_lock(?, ?)', [
            self::ADVISORY_LOCK_NAMESPACE,
            self::ADVISORY_LOCK_KEY,
        ]);
    }
}
