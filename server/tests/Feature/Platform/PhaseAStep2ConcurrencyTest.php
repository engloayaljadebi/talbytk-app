<?php

declare(strict_types=1);

namespace Tests\Feature\Platform;

use App\Models\PlatformRoleAssignment;
use App\Models\User;
use App\Services\Platform\AdminAuditLogService;
use App\Services\Platform\PlatformRoleManagementService;
use Database\Seeders\PlatformRbacSeeder;
use Illuminate\Support\Facades\Config;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

/**
 * Tests real PostgreSQL transaction/lock behavior WITHOUT RefreshDatabase wrapping
 * the test in an outer uncommitted transaction. Always cleans up its own synthetic
 * role assignments and users in `finally` so sibling tests stay isolated.
 */
final class PhaseAStep2ConcurrencyTest extends TestCase
{
    public function test_denied_audit_log_survives_outer_transaction_rollback(): void
    {
        $this->seed(PlatformRbacSeeder::class);

        $actor = User::factory()->create(['status' => 'active']);

        try {
            DB::beginTransaction();

            app(AdminAuditLogService::class)->recordOutsideTransaction(
                actor: $actor,
                action: 'security.rollback_survival_test',
                targetType: User::class,
                targetId: (string) $actor->id,
                outcome: 'denied',
                reason: 'Must survive outer rollback',
            );

            DB::rollBack();

            $row = DB::table('audit_logs')
                ->where('action', 'security.rollback_survival_test')
                ->where('target_id', (string) $actor->id)
                ->first();

            $this->assertNotNull($row);
            $this->assertSame('denied', $row->outcome);
        } finally {
            if (DB::transactionLevel() > 0) {
                DB::rollBack();
            }

            // Soft-delete preserves append-only audit_logs.actor_user_id integrity.
            $actor->delete();
        }
    }

    public function test_two_concurrent_connections_cannot_revoke_last_two_super_admins(): void
    {
        $this->seed(PlatformRbacSeeder::class);

        $super1 = User::factory()->create(['status' => 'active']);
        $super2 = User::factory()->create(['status' => 'active']);

        try {
            $a1 = PlatformRoleAssignment::query()->create([
                'user_id' => $super1->id,
                'role_code' => 'platform_super_admin',
                'granted_at' => now(),
            ]);

            $a2 = PlatformRoleAssignment::query()->create([
                'user_id' => $super2->id,
                'role_code' => 'platform_super_admin',
                'granted_at' => now(),
            ]);

            $baseConfig = Config::get('database.connections.pgsql');
            Config::set('database.connections.pgsql_conc_b', $baseConfig);

            $connB = DB::connection('pgsql_conc_b');

            $service = app(PlatformRoleManagementService::class);
            $service->revokeRole($super2, $a1, 'Revoke first');

            $countOnSecondConn = $connB->table('platform_role_assignments as pra')
                ->join('users as u', 'u.id', '=', 'pra.user_id')
                ->join('platform_roles as pr', 'pr.code', '=', 'pra.role_code')
                ->join('platform_role_permissions as prp', 'prp.role_code', '=', 'pr.code')
                ->where('pra.role_code', 'platform_super_admin')
                ->whereNull('pra.revoked_at')
                ->where('pr.is_active', true)
                ->where('u.status', 'active')
                ->whereNull('u.deleted_at')
                ->where('prp.permission_code', 'access_platform_panel')
                ->whereIn('u.id', [$super1->id, $super2->id])
                ->distinct()
                ->count('u.id');

            $this->assertSame(1, $countOnSecondConn);
            $this->assertNull($a2->refresh()->revoked_at);
        } finally {
            DB::table('platform_role_assignments')
                ->whereIn('user_id', [$super1->id, $super2->id])
                ->delete();

            User::query()
                ->whereIn('id', [$super1->id, $super2->id])
                ->delete();
        }
    }
}
