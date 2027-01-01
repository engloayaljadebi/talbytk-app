<?php

declare(strict_types=1);

namespace App\Services\Platform;

use App\Models\User;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;
use Throwable;

/**
 * Centralized platform service for user account status transitions.
 *
 * Reuses PlatformPermissionResolver, PlatformRoleManagementService (shared
 * advisory lock + last-super-admin protection), and AdminAuditLogService.
 */
final class AdminUserStatusService
{
    public function __construct(
        private readonly PlatformPermissionResolver $permissions,
        private readonly PlatformRoleManagementService $roleManagement,
        private readonly AdminAuditLogService $audit,
    ) {}

    public function suspend(User $actor, User $target, string $reason): User
    {
        return $this->transition($actor, $target, 'suspended', 'user.suspended', $reason, revokeSessions: true);
    }

    public function disable(User $actor, User $target, string $reason): User
    {
        return $this->transition($actor, $target, 'disabled', 'user.disabled', $reason, revokeSessions: true);
    }

    public function activate(User $actor, User $target, string $reason): User
    {
        return $this->transition($actor, $target, 'active', 'user.activated', $reason, revokeSessions: false);
    }

    private function transition(
        User $actor,
        User $target,
        string $newStatus,
        string $auditAction,
        string $reason,
        bool $revokeSessions,
    ): User {
        $trimmedReason = trim($reason);

        if ($trimmedReason === '') {
            throw ValidationException::withMessages([
                'reason' => 'سبب تغيير حالة الحساب مطلوب.',
            ]);
        }

        try {
            return DB::transaction(function () use ($actor, $target, $newStatus, $auditAction, $trimmedReason, $revokeSessions): User {
                $this->roleManagement->acquireSuperAdminLock();

                if (! $this->permissions->hasPermission($actor, 'suspend_users')) {
                    throw new AuthorizationException('لا تملك صلاحية تغيير حالة المستخدمين.');
                }

                if ((string) $actor->getKey() === (string) $target->getKey()) {
                    throw new AuthorizationException('لا يمكنك تغيير حالة حسابك بنفسك.');
                }

                $locked = User::query()
                    ->whereKey($target->getKey())
                    ->lockForUpdate()
                    ->firstOrFail();

                $targetIsSuperAdmin = $this->userHasActiveSuperAdminRole($locked);

                if ($targetIsSuperAdmin && ! $this->permissions->isSuperAdmin($actor)) {
                    throw new AuthorizationException('فقط مدير المنصة الأعلى يمكنه تغيير حالة حساب مدير منصة أعلى.');
                }

                if ($locked->status === $newStatus) {
                    return $locked;
                }

                if (
                    $revokeSessions
                    && $locked->status === 'active'
                    && $targetIsSuperAdmin
                ) {
                    $this->roleManagement->assertNotLastActiveSuperAdmin();
                }

                $beforeStatus = $locked->status;

                $locked->status = $newStatus;

                $revokedTokens = 0;
                $deletedSessions = null;
                $sessionDriver = (string) config('session.driver', 'database');
                $sessionRevocation = $revokeSessions ? 'unsupported_driver' : 'not_requested';

                if ($revokeSessions) {
                    $locked->remember_token = Str::random(60);
                    $revokedTokens = (int) $locked->tokens()->delete();

                    $sessionConnection = config('session.connection');
                    $sessionConnectionName = is_string($sessionConnection) && trim($sessionConnection) !== ''
                        ? trim($sessionConnection)
                        : null;
                    $sessionTable = (string) config('session.table', 'sessions');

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
                }

                $locked->save();

                $this->audit->record(
                    actor: $actor,
                    action: $auditAction,
                    targetType: User::class,
                    targetId: (string) $locked->id,
                    outcome: 'succeeded',
                    reason: $trimmedReason,
                    changes: [
                        'before' => ['status' => $beforeStatus],
                        'after' => [
                            'status' => $newStatus,
                            'revoked_tokens' => $revokedTokens,
                            'deleted_sessions' => $deletedSessions,
                            'session_driver' => $sessionDriver,
                            'session_revocation' => $sessionRevocation,
                        ],
                    ],
                    allowedKeys: [
                        'status',
                        'revoked_tokens',
                        'deleted_sessions',
                        'session_driver',
                        'session_revocation',
                    ],
                );

                return $locked->refresh();
            }, 3);
        } catch (AuthorizationException $exception) {
            $this->audit->recordOutsideTransaction($actor, $auditAction, User::class, (string) $target->getKey(), 'denied', $exception->getMessage());
            throw $exception;
        } catch (Throwable $exception) {
            $this->audit->recordOutsideTransaction($actor, $auditAction, User::class, (string) $target->getKey(), 'failed', 'User status transition failed.');
            throw $exception;
        }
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
