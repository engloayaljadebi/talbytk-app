<?php

declare(strict_types=1);

namespace Tests\Feature\Platform;

use App\Filament\Resources\AuditLogs\AuditLogResource;
use App\Filament\Resources\AuditLogs\Pages\ListAuditLogs;
use App\Models\AuditLog;
use App\Models\PlatformPermissionGrant;
use App\Models\PlatformRoleAssignment;
use App\Models\User;
use Database\Seeders\PlatformRbacSeeder;
use Filament\Facades\Filament;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Livewire\Livewire;
use Tests\TestCase;

final class PhaseB1CAuditLogResourceTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        $this->seed(PlatformRbacSeeder::class);
        Filament::setCurrentPanel(Filament::getPanel('admin'));
    }

    public function test_regular_user_and_platform_admin_without_grant_cannot_view_audit_logs(): void
    {
        $regular = User::factory()->create(['status' => 'active']);
        $admin = User::factory()->create(['status' => 'active']);

        PlatformRoleAssignment::query()->create([
            'user_id' => $admin->id,
            'role_code' => 'platform_admin',
            'granted_at' => now(),
        ]);

        foreach ([$regular, $admin] as $user) {
            $this->actingAs($user, 'web')
                ->get('/admin/audit-logs')
                ->assertForbidden();
        }
    }

    public function test_super_admin_and_independently_granted_user_can_view_read_only_audit_logs(): void
    {
        $super = User::factory()->create(['status' => 'active']);
        $auditor = User::factory()->create(['status' => 'active']);

        PlatformRoleAssignment::query()->create([
            'user_id' => $super->id,
            'role_code' => 'platform_super_admin',
            'granted_at' => now(),
        ]);

        foreach (['access_platform_panel', 'view_audit_logs'] as $permission) {
            PlatformPermissionGrant::query()->create([
                'user_id' => $auditor->id,
                'permission_code' => $permission,
                'granted_by_user_id' => $super->id,
                'granted_at' => now(),
            ]);
        }

        $log = AuditLog::query()->create([
            'actor_user_id' => $super->id,
            'actor_type' => 'platform_admin',
            'action' => 'platform_role.assigned',
            'target_type' => User::class,
            'target_id' => (string) $auditor->id,
            'outcome' => 'succeeded',
            'reason' => 'Audit test entry',
            'changes' => ['after' => ['role_code' => 'platform_supervisor']],
        ]);

        foreach ([$super, $auditor] as $viewer) {
            $this->actingAs($viewer, 'web');

            $this->assertFalse(AuditLogResource::canCreate());
            $this->assertFalse(AuditLogResource::canEdit($log));
            $this->assertFalse(AuditLogResource::canDelete($log));
            $this->assertFalse(AuditLogResource::canDeleteAny());

            $this->get('/admin/audit-logs')->assertOk();
            $this->get("/admin/audit-logs/{$log->id}")->assertOk();

            Livewire::test(ListAuditLogs::class)
                ->assertCanSeeTableRecords([$log]);
        }
    }
}
