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
 * Guarded soft-deletion for completely unused user accounts.
 *
 * Refuses deletion whenever the account is linked to commercial memberships,
 * orders, verifications, platform RBAC history, attendance, or audit history.
 * Uses SoftDeletes (never forceDelete) so the append-only audit_logs trigger
 * remains intact and the deletion event itself is permanently recorded.
 */
final class AdminUserDeletionService
{
    public function __construct(
        private readonly PlatformPermissionResolver $permissions,
        private readonly PlatformRoleManagementService $roleManagement,
        private readonly AdminAuditLogService $audit,
    ) {}

    public function deleteUnused(User $actor, User $target, string $reason): void
    {
        $trimmedReason = trim($reason);
        if ($trimmedReason === '') {
            throw ValidationException::withMessages([
                'reason' => 'سبب حذف الحساب مطلوب.',
            ]);
        }

        try {
            DB::transaction(function () use ($actor, $target, $trimmedReason): void {
                $this->roleManagement->acquireSuperAdminLock();

                if (
                    ! $this->permissions->hasPermission($actor, 'manage_users')
                    || ! $this->permissions->hasPermission($actor, 'suspend_users')
                ) {
                    throw new AuthorizationException('لا تملك صلاحية حذف المستخدمين.');
                }

                if ((string) $actor->getKey() === (string) $target->getKey()) {
                    throw new AuthorizationException('لا يمكنك حذف حسابك بنفسك.');
                }

                $locked = User::query()
                    ->whereKey($target->getKey())
                    ->lockForUpdate()
                    ->firstOrFail();

                $targetIsSuperAdmin = DB::table('platform_role_assignments as pra')
                    ->join('platform_roles as pr', 'pr.code', '=', 'pra.role_code')
                    ->where('pra.user_id', (string) $locked->getKey())
                    ->where('pra.role_code', PlatformPermissionResolver::SUPER_ADMIN_ROLE)
                    ->whereNull('pra.revoked_at')
                    ->where('pr.is_active', true)
                    ->exists();

                if ($targetIsSuperAdmin) {
                    throw ValidationException::withMessages([
                        'user' => 'لا يمكن حذف حساب مدير المنصة الأعلى.',
                    ]);
                }

                $blockingReasons = $this->findBlockingReasons((string) $locked->getKey());
                if ($blockingReasons !== []) {
                    throw ValidationException::withMessages([
                        'user' => 'لا يمكن حذف المستخدم لارتباطه بالعمليات التالية: '.implode('، ', $blockingReasons).'. استخدم الإيقاف أو التعطيل بدلاً من الحذف.',
                    ]);
                }

                // Revoke Sanctum tokens and database sessions before soft-deleting.
                $revokedTokens = (int) $locked->tokens()->delete();
                $deletedSessions = null;
                if ((string) config('session.driver', 'database') === 'database') {
                    $conn = config('session.connection');
                    $connName = is_string($conn) && trim($conn) !== '' ? trim($conn) : null;
                    $table = (string) config('session.table', 'sessions');
                    $schema = $connName !== null ? Schema::connection($connName) : Schema::connection(null);

                    if ($schema->hasTable($table)) {
                        $db = $connName !== null ? DB::connection($connName) : DB::connection();
                        $deletedSessions = (int) $db->table($table)
                            ->where('user_id', (string) $locked->getKey())
                            ->delete();
                    }
                }

                $before = [
                    'username' => $locked->username,
                    'status' => $locked->status,
                ];
                $targetId = (string) $locked->getKey();

                $locked->remember_token = Str::random(60);
                $locked->status = 'disabled';
                $locked->save();
                $locked->delete();

                $this->audit->record(
                    actor: $actor,
                    action: 'user.deleted_unused',
                    targetType: User::class,
                    targetId: $targetId,
                    outcome: 'succeeded',
                    reason: $trimmedReason,
                    changes: [
                        'before' => $before,
                        'after' => [
                            'deleted' => true,
                            'revoked_tokens' => $revokedTokens,
                            'deleted_sessions' => $deletedSessions,
                        ],
                    ],
                    allowedKeys: ['username', 'status', 'deleted', 'revoked_tokens', 'deleted_sessions'],
                );
            }, 3);
        } catch (AuthorizationException $exception) {
            $this->audit->recordOutsideTransaction(
                $actor,
                'user.deleted_unused',
                User::class,
                (string) $target->getKey(),
                'denied',
                $exception->getMessage(),
            );
            throw $exception;
        } catch (Throwable $exception) {
            $this->audit->recordOutsideTransaction(
                $actor,
                'user.deleted_unused',
                User::class,
                (string) $target->getKey(),
                'failed',
                $exception instanceof ValidationException ? 'User deletion blocked by existing records.' : 'User deletion failed.',
            );
            throw $exception;
        }
    }

    /** @return list<string> */
    private function findBlockingReasons(string $userId): array
    {
        $reasons = [];

        $checks = [
            ['table' => 'business_memberships', 'column' => 'user_id', 'label' => 'عضويات أنشطة تجارية'],
            ['table' => 'orders', 'column' => 'user_id', 'label' => 'طلبات'],
            ['table' => 'order_recipient_fulfillment_histories', 'column' => 'actor_user_id', 'label' => 'سجل تنفيذ طلبات'],
            ['table' => 'verifications', 'column' => 'requested_by_user_id', 'label' => 'طلبات اعتماد'],
            ['table' => 'verifications', 'column' => 'reviewed_by_user_id', 'label' => 'مراجعات اعتماد'],
            ['table' => 'verification_events', 'column' => 'actor_user_id', 'label' => 'أحداث اعتماد'],
            ['table' => 'platform_role_assignments', 'column' => 'user_id', 'label' => 'أدوار منصة'],
            ['table' => 'platform_permission_grants', 'column' => 'user_id', 'label' => 'صلاحيات منصة'],
            ['table' => 'audit_logs', 'column' => 'actor_user_id', 'label' => 'سجل تدقيق'],
            ['table' => 'attendance_records', 'column' => 'recorded_by_user_id', 'label' => 'سجلات حضور'],
        ];

        foreach ($checks as $check) {
            if (! Schema::hasTable($check['table'])) {
                continue;
            }

            if (DB::table($check['table'])->where($check['column'], $userId)->exists()) {
                $reasons[] = $check['label'];
            }
        }

        return array_values(array_unique($reasons));
    }
}
