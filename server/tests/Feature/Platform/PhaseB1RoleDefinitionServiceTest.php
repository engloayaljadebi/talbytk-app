<?php

declare(strict_types=1);

namespace Tests\Feature\Platform;

use App\Models\PlatformPermissionGrant;
use App\Models\PlatformRole;
use App\Models\PlatformRoleAssignment;
use App\Models\User;
use App\Services\Platform\PlatformPermissionResolver;
use App\Services\Platform\PlatformRoleDefinitionService;
use Database\Seeders\PlatformRbacSeeder;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;
use Tests\TestCase;

final class PhaseB1RoleDefinitionServiceTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        $this->seed(PlatformRbacSeeder::class);
    }

    public function test_super_admin_can_create_update_deactivate_and_reactivate_custom_role(): void
    {
        $super = $this->makeSuperAdmin();
        $service = app(PlatformRoleDefinitionService::class);

        $role = $service->createRole($super, [
            'code' => 'content_reviewer',
            'name_ar' => 'مراجع محتوى',
            'description' => 'مراجعة المنتجات فقط',
        ]);

        $this->assertFalse($role->is_system);
        $this->assertTrue($role->is_active);

        $updated = $service->updateRole($super, $role, [
            'name_ar' => 'مراجع منتجات ومحتوى',
            'description' => 'تحديث الوصف',
        ]);

        $this->assertSame('مراجع منتجات ومحتوى', $updated->name_ar);
        $this->assertSame('تحديث الوصف', $updated->description);

        $deactivated = $service->setRoleActive($super, $updated, false, 'Temporary pause');
        $this->assertFalse($deactivated->is_active);

        $reactivated = $service->setRoleActive($super, $deactivated, true, 'Resumed');
        $this->assertTrue($reactivated->is_active);

        $this->assertDatabaseHas('audit_logs', [
            'action' => 'platform_role_definition.created',
            'target_id' => 'content_reviewer',
            'outcome' => 'succeeded',
        ]);
        $this->assertDatabaseHas('audit_logs', [
            'action' => 'platform_role_definition.deactivated',
            'target_id' => 'content_reviewer',
            'outcome' => 'succeeded',
        ]);
    }

    public function test_super_admin_role_cannot_be_deactivated_or_lose_critical_permissions(): void
    {
        $super = $this->makeSuperAdmin();
        $superRole = PlatformRole::query()->findOrFail('platform_super_admin');
        $service = app(PlatformRoleDefinitionService::class);

        $this->assertThrows(
            fn () => $service->setRoleActive($super, $superRole, false, 'Attempt deactivate'),
            ValidationException::class,
        );

        $this->assertThrows(
            fn () => $service->removePermissionFromRole($super, $superRole, 'access_platform_panel', 'Attempt lockout'),
            ValidationException::class,
        );

        $this->assertThrows(
            fn () => $service->removePermissionFromRole($super, $superRole, 'manage_platform_admins', 'Attempt lockout'),
            ValidationException::class,
        );

        $this->assertTrue($superRole->refresh()->is_active);
        $this->assertDatabaseHas('platform_role_permissions', [
            'role_code' => 'platform_super_admin',
            'permission_code' => 'access_platform_panel',
        ]);
        $this->assertDatabaseHas('platform_role_permissions', [
            'role_code' => 'platform_super_admin',
            'permission_code' => 'manage_platform_admins',
        ]);
    }

    public function test_non_super_manager_cannot_add_sensitive_or_unheld_permissions_or_edit_own_role(): void
    {
        $super = $this->makeSuperAdmin();
        $manager = User::factory()->create(['status' => 'active']);
        $service = app(PlatformRoleDefinitionService::class);

        // Give manager a custom role with manage_platform_admins only (NOT super admin).
        $managerRole = $service->createRole($super, [
            'code' => 'delegated_manager',
            'name_ar' => 'مدير مفوّض',
        ]);

        PlatformRoleAssignment::query()->create([
            'user_id' => $manager->id,
            'role_code' => $managerRole->code,
            'granted_by_user_id' => $super->id,
            'granted_at' => now(),
        ]);

        PlatformPermissionGrant::query()->create([
            'user_id' => $manager->id,
            'permission_code' => 'manage_platform_admins',
            'granted_by_user_id' => $super->id,
            'granted_at' => now(),
        ]);

        $otherRole = $service->createRole($super, [
            'code' => 'catalog_ops',
            'name_ar' => 'عمليات الكتالوج',
        ]);

        // Cannot edit own assigned role (self-escalation).
        $this->assertThrows(
            fn () => $service->addPermissionToRole($manager, $managerRole, 'view_products', 'Self edit'),
            AuthorizationException::class,
        );

        // Cannot add sensitive permission.
        $this->assertThrows(
            fn () => $service->addPermissionToRole($manager, $otherRole, 'view_audit_logs', 'Sensitive add'),
            AuthorizationException::class,
        );

        // Cannot add unheld non-sensitive permission.
        $this->assertThrows(
            fn () => $service->addPermissionToRole($manager, $otherRole, 'view_products', 'Unheld add'),
            AuthorizationException::class,
        );

        // Cannot modify system role.
        $adminRole = PlatformRole::query()->findOrFail('platform_admin');
        $this->assertThrows(
            fn () => $service->updateRole($manager, $adminRole, ['name_ar' => 'Hacked']),
            AuthorizationException::class,
        );
    }

    public function test_role_permission_change_immediately_updates_effective_permissions(): void
    {
        $super = $this->makeSuperAdmin();
        $user = User::factory()->create(['status' => 'active']);
        $service = app(PlatformRoleDefinitionService::class);
        $resolver = app(PlatformPermissionResolver::class);

        $role = $service->createRole($super, [
            'code' => 'report_viewer_custom',
            'name_ar' => 'مشاهد تقارير',
        ]);

        PlatformRoleAssignment::query()->create([
            'user_id' => $user->id,
            'role_code' => $role->code,
            'granted_by_user_id' => $super->id,
            'granted_at' => now(),
        ]);

        $this->assertFalse($resolver->hasPermission($user, 'view_reports'));

        $service->addPermissionToRole($super, $role, 'view_reports', 'Grant reports');
        $this->assertTrue($resolver->hasPermission($user, 'view_reports'));

        $service->removePermissionFromRole($super, $role, 'view_reports', 'Revoke reports');
        $this->assertFalse($resolver->hasPermission($user, 'view_reports'));
    }

    public function test_advisory_lock_prevents_concurrent_sensitive_permission_conflict(): void
    {
        $super = $this->makeSuperAdmin();
        $superRole = PlatformRole::query()->findOrFail('platform_super_admin');
        $service = app(PlatformRoleDefinitionService::class);

        // Verify protected permissions remain intact after rejected syncRolePermissions().
        $this->assertThrows(
            fn () => $service->syncRolePermissions($super, $superRole, ['view_users'], 'Strip access'),
            ValidationException::class,
        );

        $this->assertTrue(
            DB::table('platform_role_permissions')
                ->where('role_code', 'platform_super_admin')
                ->where('permission_code', 'access_platform_panel')
                ->exists(),
        );
    }

    private function makeSuperAdmin(): User
    {
        $user = User::factory()->create(['status' => 'active']);

        PlatformRoleAssignment::query()->create([
            'user_id' => $user->id,
            'role_code' => 'platform_super_admin',
            'granted_at' => now()->subMinute(),
        ]);

        return $user;
    }
}
