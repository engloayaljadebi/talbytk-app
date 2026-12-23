<?php

declare(strict_types=1);

namespace App\Services\Platform;

use App\Models\PlatformPermission;
use App\Models\PlatformRole;
use App\Models\PlatformRoleAssignment;
use App\Models\User;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;
use Illuminate\Validation\Rule;
use Illuminate\Validation\ValidationException;
use Throwable;

/**
 * Centralized service for platform role definitions and role-permission mappings.
 *
 * Reuses PlatformPermissionResolver, PlatformRoleManagementService (shared
 * PostgreSQL advisory lock), and AdminAuditLogService.
 */
final class PlatformRoleDefinitionService
{
    /** @var list<string> */
    private const SUPER_ADMIN_ONLY_PERMISSIONS = [
        'view_private_documents',
        'view_audit_logs',
        'manage_platform_admins',
    ];

    /** @var list<string> */
    private const PROTECTED_SUPER_ADMIN_PERMISSIONS = [
        'access_platform_panel',
        'manage_platform_admins',
    ];

    public function __construct(
        private readonly PlatformPermissionResolver $permissions,
        private readonly PlatformRoleManagementService $roleManagement,
        private readonly AdminAuditLogService $audit,
    ) {}

    /**
     * @param  array<string, mixed>  $input
     */
    public function createRole(User $actor, array $input): PlatformRole
    {
        try {
            return DB::transaction(function () use ($actor, $input): PlatformRole {
                $this->roleManagement->acquireSuperAdminLock();
                $this->authorizeManager($actor);

                $data = Validator::make([
                    'code' => strtolower(trim((string) ($input['code'] ?? ''))),
                    'name_ar' => trim((string) ($input['name_ar'] ?? '')),
                    'description' => isset($input['description']) ? (trim((string) $input['description']) ?: null) : null,
                ], [
                    'code' => [
                        'required',
                        'string',
                        'min:3',
                        'max:50',
                        'regex:/^[a-z][a-z0-9_]*$/',
                        Rule::unique('platform_roles', 'code'),
                    ],
                    'name_ar' => ['required', 'string', 'min:2', 'max:120'],
                    'description' => ['nullable', 'string', 'max:1000'],
                ])->validate();

                // Custom roles created through management can never be system roles.
                $role = PlatformRole::query()->create([
                    'code' => $data['code'],
                    'name_ar' => $data['name_ar'],
                    'description' => $data['description'],
                    'is_system' => false,
                    'is_active' => true,
                ]);

                $this->audit->record(
                    actor: $actor,
                    action: 'platform_role_definition.created',
                    targetType: PlatformRole::class,
                    targetId: $role->code,
                    outcome: 'succeeded',
                    changes: [
                        'after' => [
                            'code' => $role->code,
                            'name_ar' => $role->name_ar,
                            'is_system' => false,
                            'is_active' => true,
                        ],
                    ],
                    allowedKeys: ['code', 'name_ar', 'is_system', 'is_active'],
                );

                return $role;
            }, 3);
        } catch (AuthorizationException $exception) {
            $this->audit->recordOutsideTransaction($actor, 'platform_role_definition.created', PlatformRole::class, isset($input['code']) ? (string) $input['code'] : null, 'denied', $exception->getMessage());
            throw $exception;
        } catch (Throwable $exception) {
            $this->audit->recordOutsideTransaction($actor, 'platform_role_definition.created', PlatformRole::class, isset($input['code']) ? (string) $input['code'] : null, 'failed', $exception->getMessage());
            throw $exception;
        }
    }

    /**
     * @param  array<string, mixed>  $input
     */
    public function updateRole(User $actor, PlatformRole $role, array $input): PlatformRole
    {
        try {
            return DB::transaction(function () use ($actor, $role, $input): PlatformRole {
                $this->roleManagement->acquireSuperAdminLock();
                $this->authorizeManager($actor);

                $locked = PlatformRole::query()
                    ->whereKey($role->getKey())
                    ->lockForUpdate()
                    ->firstOrFail();

                $this->authorizeRoleMutation($actor, $locked);

                $allowed = ['name_ar', 'description'];

                if (array_diff(array_keys($input), $allowed) !== []) {
                    throw ValidationException::withMessages([
                        'role' => 'تحتوي البيانات على حقول غير مسموح بتعديلها.',
                    ]);
                }

                $data = Validator::make([
                    'name_ar' => array_key_exists('name_ar', $input) ? trim((string) $input['name_ar']) : $locked->name_ar,
                    'description' => array_key_exists('description', $input) ? (trim((string) $input['description']) ?: null) : $locked->description,
                ], [
                    'name_ar' => ['required', 'string', 'min:2', 'max:120'],
                    'description' => ['nullable', 'string', 'max:1000'],
                ])->validate();

                $before = [
                    'name_ar' => $locked->name_ar,
                    'description' => $locked->description,
                ];

                $locked->fill($data)->save();

                $this->audit->record(
                    actor: $actor,
                    action: 'platform_role_definition.updated',
                    targetType: PlatformRole::class,
                    targetId: $locked->code,
                    outcome: 'succeeded',
                    changes: [
                        'before' => $before,
                        'after' => [
                            'name_ar' => $locked->name_ar,
                            'description' => $locked->description,
                        ],
                    ],
                    allowedKeys: ['name_ar', 'description'],
                );

                return $locked->refresh();
            }, 3);
        } catch (AuthorizationException $exception) {
            $this->audit->recordOutsideTransaction($actor, 'platform_role_definition.updated', PlatformRole::class, $role->code, 'denied', $exception->getMessage());
            throw $exception;
        } catch (Throwable $exception) {
            $this->audit->recordOutsideTransaction($actor, 'platform_role_definition.updated', PlatformRole::class, $role->code, 'failed', $exception->getMessage());
            throw $exception;
        }
    }

    public function setRoleActive(User $actor, PlatformRole $role, bool $isActive, string $reason): PlatformRole
    {
        $trimmedReason = trim($reason);

        if ($trimmedReason === '') {
            throw ValidationException::withMessages([
                'reason' => 'سبب تغيير حالة الدور مطلوب.',
            ]);
        }

        $action = $isActive ? 'platform_role_definition.activated' : 'platform_role_definition.deactivated';

        try {
            return DB::transaction(function () use ($actor, $role, $isActive, $trimmedReason, $action): PlatformRole {
                $this->roleManagement->acquireSuperAdminLock();
                $this->authorizeManager($actor);

                $locked = PlatformRole::query()
                    ->whereKey($role->getKey())
                    ->lockForUpdate()
                    ->firstOrFail();

                if (! $isActive && $locked->code === PlatformPermissionResolver::SUPER_ADMIN_ROLE) {
                    throw ValidationException::withMessages([
                        'is_active' => 'لا يمكن تعطيل دور مدير المنصة الأعلى مطلقاً.',
                    ]);
                }

                $this->authorizeRoleMutation($actor, $locked);

                if ((bool) $locked->is_active === $isActive) {
                    return $locked;
                }

                $beforeActive = (bool) $locked->is_active;
                $locked->is_active = $isActive;
                $locked->save();

                $this->audit->record(
                    actor: $actor,
                    action: $action,
                    targetType: PlatformRole::class,
                    targetId: $locked->code,
                    outcome: 'succeeded',
                    reason: $trimmedReason,
                    changes: [
                        'before' => ['is_active' => $beforeActive],
                        'after' => ['is_active' => $isActive],
                    ],
                    allowedKeys: ['is_active'],
                );

                return $locked->refresh();
            }, 3);
        } catch (AuthorizationException $exception) {
            $this->audit->recordOutsideTransaction($actor, $action, PlatformRole::class, $role->code, 'denied', $exception->getMessage());
            throw $exception;
        } catch (Throwable $exception) {
            $this->audit->recordOutsideTransaction($actor, $action, PlatformRole::class, $role->code, 'failed', $exception->getMessage());
            throw $exception;
        }
    }

    public function addPermissionToRole(User $actor, PlatformRole $role, string $permissionCode, string $reason): PlatformRole
    {
        $current = DB::table('platform_role_permissions')
            ->where('role_code', $role->code)
            ->pluck('permission_code')
            ->all();

        return $this->syncRolePermissions($actor, $role, [...$current, $permissionCode], $reason);
    }

    public function removePermissionFromRole(User $actor, PlatformRole $role, string $permissionCode, string $reason): PlatformRole
    {
        $current = DB::table('platform_role_permissions')
            ->where('role_code', $role->code)
            ->pluck('permission_code')
            ->all();

        $next = array_values(array_filter(
            $current,
            static fn (string $code): bool => $code !== $permissionCode,
        ));

        return $this->syncRolePermissions($actor, $role, $next, $reason);
    }

    /**
     * @param  list<string>  $permissionCodes
     */
    public function syncRolePermissions(User $actor, PlatformRole $role, array $permissionCodes, string $reason): PlatformRole
    {
        $trimmedReason = trim($reason);

        if ($trimmedReason === '') {
            throw ValidationException::withMessages([
                'reason' => 'سبب تعديل صلاحيات الدور مطلوب.',
            ]);
        }

        $requested = array_values(array_unique(array_map(
            static fn (mixed $code): string => trim((string) $code),
            $permissionCodes,
        )));

        try {
            return DB::transaction(function () use ($actor, $role, $requested, $trimmedReason): PlatformRole {
                $this->roleManagement->acquireSuperAdminLock();
                $this->authorizeManager($actor);

                $locked = PlatformRole::query()
                    ->whereKey($role->getKey())
                    ->lockForUpdate()
                    ->firstOrFail();

                $this->authorizeRoleMutation($actor, $locked);

                $actorIsSuperAdmin = $this->permissions->isSuperAdmin($actor);

                // Prevent non-super-admins from escalating their own assigned role.
                if (! $actorIsSuperAdmin) {
                    $actorHasThisRole = PlatformRoleAssignment::query()
                        ->where('user_id', $actor->id)
                        ->where('role_code', $locked->code)
                        ->whereNull('revoked_at')
                        ->exists();

                    if ($actorHasThisRole) {
                        throw new AuthorizationException('لا يمكنك تعديل صلاحيات دور مسند إليك.');
                    }
                }

                // Validate all requested permission codes exist.
                if ($requested !== []) {
                    $existingCodes = PlatformPermission::query()
                        ->whereIn('code', $requested)
                        ->pluck('code')
                        ->all();

                    $unknown = array_diff($requested, $existingCodes);

                    if ($unknown !== []) {
                        throw ValidationException::withMessages([
                            'permissions' => 'تحتوي القائمة على صلاحيات غير معروفة.',
                        ]);
                    }
                }

                $current = DB::table('platform_role_permissions')
                    ->where('role_code', $locked->code)
                    ->lockForUpdate()
                    ->pluck('permission_code')
                    ->all();

                $toAdd = array_values(array_diff($requested, $current));
                $toRemove = array_values(array_diff($current, $requested));

                if ($toAdd === [] && $toRemove === []) {
                    return $locked;
                }

                // Protect critical super admin permissions against lockout.
                if ($locked->code === PlatformPermissionResolver::SUPER_ADMIN_ROLE) {
                    $removedProtected = array_intersect($toRemove, self::PROTECTED_SUPER_ADMIN_PERMISSIONS);

                    if ($removedProtected !== []) {
                        throw ValidationException::withMessages([
                            'permissions' => 'لا يمكن إزالة صلاحيات الدخول أو إدارة المسؤولين من دور مدير المنصة الأعلى.',
                        ]);
                    }
                }

                // Enforce actor permission ceiling on additions and sensitive removals.
                foreach ($toAdd as $code) {
                    if (in_array($code, self::SUPER_ADMIN_ONLY_PERMISSIONS, true) && ! $actorIsSuperAdmin) {
                        throw new AuthorizationException("فقط مدير المنصة الأعلى يمكنه إضافة الصلاحية الحساسة: {$code}");
                    }

                    if (! $this->permissions->hasPermission($actor, $code)) {
                        throw new AuthorizationException("لا يمكنك إضافة صلاحية لا تمتلكها: {$code}");
                    }
                }

                foreach ($toRemove as $code) {
                    if (in_array($code, self::SUPER_ADMIN_ONLY_PERMISSIONS, true) && ! $actorIsSuperAdmin) {
                        throw new AuthorizationException("فقط مدير المنصة الأعلى يمكنه إزالة الصلاحية الحساسة: {$code}");
                    }
                }

                if ($toRemove !== []) {
                    DB::table('platform_role_permissions')
                        ->where('role_code', $locked->code)
                        ->whereIn('permission_code', $toRemove)
                        ->delete();
                }

                $now = now();

                foreach ($toAdd as $code) {
                    DB::table('platform_role_permissions')->insertOrIgnore([
                        'role_code' => $locked->code,
                        'permission_code' => $code,
                        'created_at' => $now,
                    ]);
                }

                // Re-verify at least one active super admin still holds access_platform_panel.
                if ($locked->code === PlatformPermissionResolver::SUPER_ADMIN_ROLE && $this->roleManagement->countActiveSuperAdmins() < 1) {
                    throw ValidationException::withMessages([
                        'permissions' => 'لا يمكن أن يفقد آخر مدير منصة أعلى نشط إمكانية الوصول.',
                    ]);
                }

                $this->audit->record(
                    actor: $actor,
                    action: 'platform_role_permissions.updated',
                    targetType: PlatformRole::class,
                    targetId: $locked->code,
                    outcome: 'succeeded',
                    reason: $trimmedReason,
                    changes: [
                        'before' => ['added' => [], 'removed' => []],
                        'after' => ['added' => $toAdd, 'removed' => $toRemove],
                    ],
                    allowedKeys: ['added', 'removed'],
                );

                return $locked->refresh();
            }, 3);
        } catch (AuthorizationException $exception) {
            $this->audit->recordOutsideTransaction($actor, 'platform_role_permissions.updated', PlatformRole::class, $role->code, 'denied', $exception->getMessage());
            throw $exception;
        } catch (Throwable $exception) {
            $this->audit->recordOutsideTransaction($actor, 'platform_role_permissions.updated', PlatformRole::class, $role->code, 'failed', $exception->getMessage());
            throw $exception;
        }
    }

    private function authorizeManager(User $actor): void
    {
        if (! $this->permissions->hasPermission($actor, 'manage_platform_admins')) {
            throw new AuthorizationException('لا تملك صلاحية إدارة أدوار المنصة.');
        }
    }

    private function authorizeRoleMutation(User $actor, PlatformRole $role): void
    {
        if (
            ($role->is_system || $role->code === PlatformPermissionResolver::SUPER_ADMIN_ROLE)
            && ! $this->permissions->isSuperAdmin($actor)
        ) {
            throw new AuthorizationException('فقط مدير المنصة الأعلى يمكنه تعديل الأدوار النظامية.');
        }
    }
}
