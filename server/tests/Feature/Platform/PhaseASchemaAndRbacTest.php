<?php

declare(strict_types=1);

namespace Tests\Feature\Platform;

use App\Models\AuditLog;
use App\Models\Business;
use App\Models\PlatformPermissionGrant;
use App\Models\PlatformRoleAssignment;
use App\Models\User;
use App\Models\Verification;
use App\Models\VerificationEvent;
use Database\Seeders\PlatformRbacSeeder;
use Illuminate\Database\QueryException;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use LogicException;
use Tests\TestCase;

final class PhaseASchemaAndRbacTest extends TestCase
{
    use RefreshDatabase;

    public function test_rbac_seeder_is_idempotent_and_isolates_sensitive_permissions(): void
    {
        $this->seed(PlatformRbacSeeder::class);
        $this->seed(PlatformRbacSeeder::class);

        $this->assertDatabaseCount('platform_roles', 3);
        $this->assertDatabaseCount('platform_permissions', 24);

        $superPerms = DB::table('platform_role_permissions')
            ->where('role_code', 'platform_super_admin')
            ->pluck('permission_code')
            ->all();

        $adminPerms = DB::table('platform_role_permissions')
            ->where('role_code', 'platform_admin')
            ->pluck('permission_code')
            ->all();

        $this->assertContains('view_private_documents', $superPerms);
        $this->assertContains('view_audit_logs', $superPerms);
        $this->assertContains('manage_platform_admins', $superPerms);
        $this->assertContains('manage_platform_settings', $superPerms);
        $this->assertContains('manage_product_catalog_schema', $superPerms);
        $this->assertContains('revoke_supplier_approvals', $superPerms);
        $this->assertContains('revoke_shop_approvals', $superPerms);

        $this->assertContains('revoke_supplier_approvals', $adminPerms);
        $this->assertContains('revoke_shop_approvals', $adminPerms);
        $this->assertContains('manage_product_catalog_schema', $adminPerms);
        $this->assertNotContains('view_private_documents', $adminPerms);
        $this->assertNotContains('view_audit_logs', $adminPerms);
        $this->assertNotContains('manage_platform_admins', $adminPerms);
        $this->assertNotContains('manage_platform_settings', $adminPerms);

        // Re-running the seeder must not re-activate disabled roles or overwrite created_at.
        $originalCreatedAt = DB::table('platform_roles')
            ->where('code', 'platform_supervisor')
            ->value('created_at');

        DB::table('platform_roles')
            ->where('code', 'platform_supervisor')
            ->update(['is_active' => false]);

        $this->travel(1)->hour();
        $this->seed(PlatformRbacSeeder::class);

        $supervisor = DB::table('platform_roles')
            ->where('code', 'platform_supervisor')
            ->first();

        $this->assertFalse((bool) $supervisor->is_active);
        $this->assertSame($originalCreatedAt, $supervisor->created_at);
    }

    public function test_role_assignments_preserve_history_and_block_duplicate_active(): void
    {
        $this->seed(PlatformRbacSeeder::class);

        $superAdmin = User::factory()->create(['status' => 'active']);
        $target = User::factory()->create(['status' => 'active']);

        $first = PlatformRoleAssignment::query()->create([
            'user_id' => $target->id,
            'role_code' => 'platform_supervisor',
            'granted_by_user_id' => $superAdmin->id,
            'granted_at' => now()->subHour(),
            'grant_reason' => 'Initial assignment',
        ]);

        // Duplicate active assignment must fail via partial unique index.
        $this->assertThrows(
            fn () => DB::transaction(fn () => PlatformRoleAssignment::query()->create([
                'user_id' => $target->id,
                'role_code' => 'platform_supervisor',
                'granted_by_user_id' => $superAdmin->id,
                'granted_at' => now(),
            ])),
            QueryException::class,
        );

        $first->update([
            'revoked_by_user_id' => $superAdmin->id,
            'revoked_at' => now()->subMinutes(10),
            'revoke_reason' => 'Temporary rotation',
        ]);

        // Re-grant after revoke succeeds and preserves the previous history row.
        PlatformRoleAssignment::query()->create([
            'user_id' => $target->id,
            'role_code' => 'platform_supervisor',
            'granted_by_user_id' => $superAdmin->id,
            'granted_at' => now(),
            'grant_reason' => 'Re-granted',
        ]);

        $this->assertSame(
            2,
            PlatformRoleAssignment::query()
                ->where('user_id', $target->id)
                ->where('role_code', 'platform_supervisor')
                ->count(),
        );
    }

    public function test_permission_grants_require_revoked_by_and_preserve_history(): void
    {
        $this->seed(PlatformRbacSeeder::class);

        $superAdmin = User::factory()->create(['status' => 'active']);
        $target = User::factory()->create(['status' => 'active']);

        // Missing revoked_by_user_id when revoked_at is set must fail CHECK constraint.
        $this->assertThrows(
            fn () => DB::transaction(fn () => PlatformPermissionGrant::query()->create([
                'user_id' => $target->id,
                'permission_code' => 'view_audit_logs',
                'granted_by_user_id' => $superAdmin->id,
                'granted_at' => now()->subHour(),
                'revoked_at' => now(),
                'revoked_by_user_id' => null,
            ])),
            QueryException::class,
        );

        $grant = PlatformPermissionGrant::query()->create([
            'user_id' => $target->id,
            'permission_code' => 'view_audit_logs',
            'granted_by_user_id' => $superAdmin->id,
            'granted_at' => now()->subHour(),
            'grant_reason' => 'Audit duty',
        ]);

        $this->assertThrows(
            fn () => DB::transaction(fn () => PlatformPermissionGrant::query()->create([
                'user_id' => $target->id,
                'permission_code' => 'view_audit_logs',
                'granted_by_user_id' => $superAdmin->id,
                'granted_at' => now(),
            ])),
            QueryException::class,
        );

        $grant->update([
            'revoked_by_user_id' => $superAdmin->id,
            'revoked_at' => now()->subMinutes(5),
            'revoke_reason' => 'Duty ended',
        ]);

        PlatformPermissionGrant::query()->create([
            'user_id' => $target->id,
            'permission_code' => 'view_audit_logs',
            'granted_by_user_id' => $superAdmin->id,
            'granted_at' => now(),
            'grant_reason' => 'Audit duty renewed',
        ]);

        $this->assertSame(
            2,
            PlatformPermissionGrant::query()
                ->where('user_id', $target->id)
                ->where('permission_code', 'view_audit_logs')
                ->count(),
        );
    }

    public function test_audit_logs_and_verification_events_are_append_only(): void
    {
        $actor = User::factory()->create(['status' => 'active']);
        $business = Business::query()->create(['name' => 'Test Biz', 'status' => 'active']);

        $log = AuditLog::query()->create([
            'actor_user_id' => $actor->id,
            'actor_type' => 'platform_admin',
            'acting_on_behalf_of_business_id' => $business->id,
            'action' => 'business.viewed',
            'target_type' => Business::class,
            'target_id' => $business->id,
            'outcome' => 'succeeded',
        ]);

        $this->assertThrows(fn () => $log->update(['reason' => 'tamper']), LogicException::class);
        $this->assertThrows(fn () => $log->delete(), LogicException::class);
        $this->assertThrows(
            fn () => DB::transaction(fn () => DB::table('audit_logs')->where('id', $log->id)->update(['reason' => 'tamper'])),
            QueryException::class,
        );
        $this->assertThrows(
            fn () => DB::transaction(fn () => DB::table('audit_logs')->where('id', $log->id)->delete()),
            QueryException::class,
        );

        $verification = Verification::query()->create([
            'verification_type_code' => 'supplier_approval',
            'business_id' => $business->id,
            'requested_by_user_id' => $actor->id,
            'status' => 'requires_info',
            'requested_at' => now()->subHour(),
            'reviewed_at' => now(),
            'review_note' => 'Please upload license',
        ]);

        $event = VerificationEvent::query()->create([
            'verification_id' => $verification->id,
            'actor_user_id' => $actor->id,
            'from_status' => 'pending',
            'to_status' => 'requires_info',
            'note' => 'Please upload license',
        ]);

        $this->assertThrows(fn () => $event->update(['note' => 'tamper']), LogicException::class);
        $this->assertThrows(fn () => $event->delete(), LogicException::class);
        $this->assertThrows(
            fn () => DB::transaction(fn () => DB::table('verification_events')->where('id', $event->id)->update(['note' => 'tamper'])),
            QueryException::class,
        );
        $this->assertThrows(
            fn () => DB::transaction(fn () => DB::table('verification_events')->where('id', $event->id)->delete()),
            QueryException::class,
        );

        // Partial unique index must block a second active verification while status is requires_info.
        $this->assertThrows(
            fn () => DB::transaction(fn () => Verification::query()->create([
                'verification_type_code' => 'supplier_approval',
                'business_id' => $business->id,
                'requested_by_user_id' => $actor->id,
                'status' => 'pending',
                'requested_at' => now(),
            ])),
            QueryException::class,
        );
    }
}
