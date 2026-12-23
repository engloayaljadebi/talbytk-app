<?php

declare(strict_types=1);

namespace Tests\Feature\Platform;

use App\Filament\Resources\PlatformPermissionGrants\Pages\ManagePlatformPermissionGrants;
use App\Filament\Resources\PlatformRoleAssignments\Pages\ManagePlatformRoleAssignments;
use App\Filament\Resources\PlatformRoles\Pages\ManagePlatformRoles;
use App\Models\PlatformPermissionGrant;
use App\Models\PlatformRole;
use App\Models\PlatformRoleAssignment;
use App\Models\User;
use Database\Seeders\PlatformRbacSeeder;
use Filament\Facades\Filament;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Livewire\Livewire;
use Tests\TestCase;

final class PhaseB1BRbacFilamentTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        $this->seed(PlatformRbacSeeder::class);
        Filament::setCurrentPanel(Filament::getPanel('admin'));
    }

    public function test_unauthorized_users_and_regular_platform_admin_cannot_access_rbac_resources(): void
    {
        $regular = User::factory()->create(['status' => 'active']);
        $admin = User::factory()->create(['status' => 'active']);

        PlatformRoleAssignment::query()->create([
            'user_id' => $admin->id,
            'role_code' => 'platform_admin',
            'granted_at' => now(),
        ]);

        foreach ([$regular, $admin] as $user) {
            $this->actingAs($user, 'web')->get('/admin/platform-roles')->assertForbidden();
            $this->actingAs($user, 'web')->get('/admin/platform-role-assignments')->assertForbidden();
            $this->actingAs($user, 'web')->get('/admin/platform-permission-grants')->assertForbidden();
        }
    }

    public function test_super_admin_can_create_edit_toggle_and_manage_permissions_on_custom_role(): void
    {
        $super = $this->makeSuperAdmin();
        $this->actingAs($super, 'web');

        Livewire::test(ManagePlatformRoles::class)
            ->callAction('createRole', data: [
                'code' => 'catalog_moderator',
                'name_ar' => 'مشرف كتالوج',
                'description' => 'إشراف أولي',
            ])
            ->assertHasNoActionErrors();

        $role = PlatformRole::query()->findOrFail('catalog_moderator');
        $this->assertFalse($role->is_system);
        $this->assertTrue($role->is_active);

        Livewire::test(ManagePlatformRoles::class)
            ->callTableAction('editRole', $role, data: [
                'name_ar' => 'مشرف منتجات',
                'description' => 'وصف محدّث',
            ])
            ->assertHasNoTableActionErrors();

        $this->assertSame('مشرف منتجات', $role->refresh()->name_ar);

        Livewire::test(ManagePlatformRoles::class)
            ->callTableAction('managePermissions', $role, data: [
                'permissions' => ['view_products', 'moderate_products'],
                'reason' => 'Initial catalog permissions',
            ])
            ->assertHasNoTableActionErrors();

        $this->assertDatabaseHas('platform_role_permissions', [
            'role_code' => 'catalog_moderator',
            'permission_code' => 'view_products',
        ]);

        Livewire::test(ManagePlatformRoles::class)
            ->callTableAction('toggleActive', $role, data: [
                'reason' => 'Temporary disable',
            ])
            ->assertHasNoTableActionErrors();

        $this->assertFalse($role->refresh()->is_active);

        $this->assertDatabaseHas('audit_logs', [
            'action' => 'platform_role_definition.created',
            'target_id' => 'catalog_moderator',
            'outcome' => 'succeeded',
        ]);
        $this->assertDatabaseHas('audit_logs', [
            'action' => 'platform_role_permissions.updated',
            'target_id' => 'catalog_moderator',
            'outcome' => 'succeeded',
        ]);
    }

    public function test_super_admin_role_is_protected_in_filament(): void
    {
        $super = $this->makeSuperAdmin();
        $superRole = PlatformRole::query()->findOrFail('platform_super_admin');
        $this->actingAs($super, 'web');

        Livewire::test(ManagePlatformRoles::class)
            ->assertTableActionHidden('toggleActive', $superRole)
            ->callTableAction('managePermissions', $superRole, data: [
                'permissions' => ['view_users'],
                'reason' => 'Attempt strip access',
            ])
            ->assertHasTableActionErrors();

        $this->assertTrue($superRole->refresh()->is_active);
        $this->assertDatabaseHas('platform_role_permissions', [
            'role_code' => 'platform_super_admin',
            'permission_code' => 'access_platform_panel',
        ]);
    }

    public function test_super_admin_can_assign_and_revoke_roles_and_direct_permissions(): void
    {
        $super = $this->makeSuperAdmin();
        $target = User::factory()->create(['status' => 'active']);
        $this->actingAs($super, 'web');

        Livewire::test(ManagePlatformRoleAssignments::class)
            ->callAction('assignRole', data: [
                'user_id' => $target->id,
                'role_code' => 'platform_supervisor',
                'reason' => 'Onboard supervisor',
            ])
            ->assertHasNoActionErrors();

        $assignment = PlatformRoleAssignment::query()
            ->where('user_id', $target->id)
            ->where('role_code', 'platform_supervisor')
            ->whereNull('revoked_at')
            ->firstOrFail();

        Livewire::test(ManagePlatformRoleAssignments::class)
            ->callTableAction('revokeRole', $assignment, data: [
                'reason' => 'Role completed',
            ])
            ->assertHasNoTableActionErrors();

        $this->assertNotNull($assignment->refresh()->revoked_at);
        $this->assertSame($super->id, $assignment->revoked_by_user_id);

        Livewire::test(ManagePlatformPermissionGrants::class)
            ->callAction('grantPermission', data: [
                'user_id' => $target->id,
                'permission_code' => 'view_audit_logs',
                'reason' => 'Audit review',
            ])
            ->assertHasNoActionErrors();

        $grant = PlatformPermissionGrant::query()
            ->where('user_id', $target->id)
            ->where('permission_code', 'view_audit_logs')
            ->whereNull('revoked_at')
            ->firstOrFail();

        Livewire::test(ManagePlatformPermissionGrants::class)
            ->callTableAction('revokePermission', $grant, data: [
                'reason' => 'Audit ended',
            ])
            ->assertHasNoTableActionErrors();

        $this->assertNotNull($grant->refresh()->revoked_at);
        $this->assertSame($super->id, $grant->revoked_by_user_id);

        $this->assertDatabaseHas('audit_logs', [
            'action' => 'platform_role.assigned',
            'outcome' => 'succeeded',
        ]);
        $this->assertDatabaseHas('audit_logs', [
            'action' => 'platform_permission.granted',
            'outcome' => 'succeeded',
        ]);
    }

    public function test_last_super_admin_and_self_escalation_are_blocked_from_filament(): void
    {
        $super = $this->makeSuperAdmin();
        $superAssignment = PlatformRoleAssignment::query()
            ->where('user_id', $super->id)
            ->where('role_code', 'platform_super_admin')
            ->firstOrFail();

        $this->actingAs($super, 'web');

        // Self-revocation is rejected via centralized service.
        Livewire::test(ManagePlatformRoleAssignments::class)
            ->callTableAction('revokeRole', $superAssignment, data: [
                'reason' => 'Self revoke attempt',
            ]);

        $this->assertNull($superAssignment->refresh()->revoked_at);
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
