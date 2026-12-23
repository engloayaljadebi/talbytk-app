<?php

declare(strict_types=1);

namespace App\Services\Platform;

use App\Models\User;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;
use Throwable;

/**
 * Admin-triggered secure password rotation without creating reset tokens or
 * sending plaintext secrets.
 *
 * Hashing:
 * - Relies on User's single `'password' => 'hashed'` cast (no double hashing).
 *
 * Session revocation:
 * - Supports immediate deletion only when `session.driver === 'database'`,
 *   using the exact configured `session.connection` and `session.table`.
 * - For other drivers (`redis`, `file`, `cookie`, `array`), `deleted_sessions`
 *   is recorded as `null` with `session_revocation = 'unsupported_driver'`
 *   so audit logs never falsely claim sessions were revoked.
 */
final class AdminPasswordResetService
{
    public function __construct(
        private readonly PlatformPermissionResolver $permissions,
        private readonly PlatformRoleManagementService $roleManagement,
        private readonly AdminAuditLogService $audit,
    ) {}

    public function rotate(User $actor, User $target, string $newPassword, string $reason): User
    {
        $trimmedReason = trim($reason);

        if ($trimmedReason === '') {
            throw ValidationException::withMessages([
                'reason' => 'سبب إعادة تعيين كلمة المرور مطلوب.',
            ]);
        }

        Validator::make(
            ['password' => $newPassword],
            ['password' => ['required', 'string', 'min:12', 'max:200']],
            [
                'password.min' => 'يجب أن تتكون كلمة المرور الجديدة من 12 حرفاً على الأقل.',
            ],
        )->validate();

        try {
            return DB::transaction(function () use ($actor, $target, $newPassword, $trimmedReason): User {
                $this->roleManagement->acquireSuperAdminLock();

                if (
                    ! $this->permissions->hasPermission($actor, 'manage_users')
                    || ! $this->permissions->hasPermission($actor, 'suspend_users')
                ) {
                    throw new AuthorizationException('لا تملك صلاحية إعادة تعيين كلمة مرور المستخدم.');
                }

                if ((string) $actor->getKey() === (string) $target->getKey()) {
                    throw new AuthorizationException('لا يمكنك إعادة تعيين كلمة مرور حسابك من لوحة إدارة المستخدمين.');
                }

                $locked = User::query()
                    ->whereKey($target->getKey())
                    ->lockForUpdate()
                    ->firstOrFail();

                $targetIsSuperAdmin = $this->userHasActiveSuperAdminRole($locked);

                if ($targetIsSuperAdmin && ! $this->permissions->isSuperAdmin($actor)) {
                    throw new AuthorizationException('فقط مدير المنصة الأعلى يمكنه إعادة تعيين كلمة مرور مدير منصة أعلى.');
                }

                // Uses User's canonical `'password' => 'hashed'` cast (no redundant Hash::make).
                $locked->password = $newPassword;
                $locked->remember_token = Str::random(60);
                $locked->save();

                $revokedTokens = (int) $locked->tokens()->delete();

                $sessionDriver = (string) config('session.driver', 'database');
                $sessionConnection = config('session.connection');
                $sessionConnectionName = is_string($sessionConnection) && trim($sessionConnection) !== ''
                    ? trim($sessionConnection)
                    : null;
                $sessionTable = (string) config('session.table', 'sessions');

                $deletedSessions = null;
                $sessionRevocation = 'unsupported_driver';

                if ($sessionDriver === 'database') {
                    $schema = $sessionConnectionName !== null
                        ? Schema::connection($sessionConnectionName)
                        : Schema::connection(null);

                    if ($schema->hasTable($sessionTable)) {
                        $db = $sessionConnectionName !== null
                            ? DB::connection($sessionConnectionName)
                            : DB::connection();

                        $deletedSessions = (int) $db->table($sessionTable)
                            ->where('user_id', (string) $locked->getKey())
                            ->delete();
                        $sessionRevocation = 'database_deleted';
                    } else {
                        $sessionRevocation = 'table_missing';
                    }
                }

                $this->audit->record(
                    actor: $actor,
                    action: 'user.password_rotated',
                    targetType: User::class,
                    targetId: (string) $locked->getKey(),
                    outcome: 'succeeded',
                    reason: $trimmedReason,
                    changes: [
                        'after' => [
                            'password_rotated' => true,
                            'revoked_tokens' => $revokedTokens,
                            'deleted_sessions' => $deletedSessions,
                            'session_driver' => $sessionDriver,
                            'session_revocation' => $sessionRevocation,
                        ],
                    ],
                    allowedKeys: [
                        'password_rotated',
                        'revoked_tokens',
                        'deleted_sessions',
                        'session_driver',
                        'session_revocation',
                    ],
                );

                return $locked->refresh();
            }, 3);
        } catch (AuthorizationException $exception) {
            $this->audit->recordOutsideTransaction(
                $actor,
                'user.password_rotated',
                User::class,
                (string) $target->getKey(),
                'denied',
                $exception->getMessage(),
            );
            throw $exception;
        } catch (Throwable) {
            $this->audit->recordOutsideTransaction(
                $actor,
                'user.password_rotated',
                User::class,
                (string) $target->getKey(),
                'failed',
                'Password rotation failed.',
            );
            throw new \RuntimeException('تعذر إعادة تعيين كلمة المرور.');
        }
    }

    public function canRotatePasswordFor(User $actor, User $target): bool
    {
        if (
            (string) $actor->getKey() === (string) $target->getKey()
            || ! $this->permissions->hasPermission($actor, 'manage_users')
            || ! $this->permissions->hasPermission($actor, 'suspend_users')
        ) {
            return false;
        }

        if ($this->userHasActiveSuperAdminRole($target) && ! $this->permissions->isSuperAdmin($actor)) {
            return false;
        }

        return true;
    }

    private function userHasActiveSuperAdminRole(User $user): bool
    {
        return DB::table('platform_role_assignments as pra')
            ->join('platform_roles as pr', 'pr.code', '=', 'pra.role_code')
            ->where('pra.user_id', (string) $user->getKey())
            ->where('pra.role_code', PlatformPermissionResolver::SUPER_ADMIN_ROLE)
            ->whereNull('pra.revoked_at')
            ->where('pr.is_active', true)
            ->exists();
    }
}
