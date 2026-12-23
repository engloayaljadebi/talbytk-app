<?php

declare(strict_types=1);

namespace Tests\Feature\Platform;

use App\Models\AuditLog;
use App\Models\PlatformPermissionGrant;
use App\Models\PlatformRole;
use App\Models\PlatformRoleAssignment;
use App\Models\User;
use App\Services\Platform\AdminAuditLogService;
use App\Services\Platform\PlatformPermissionResolver;
use App\Services\Platform\PlatformRoleManagementService;
use Database\Seeders\PlatformRbacSeeder;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Config;
use Illuminate\Support\Facades\Crypt;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Gate;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Storage;
use Illuminate\Validation\ValidationException;
use RuntimeException;
use Tests\TestCase;

final class PhaseAStep2ServicesTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        $this->seed(PlatformRbacSeeder::class);
    }

    public function test_permission_resolver_combines_roles_and_direct_grants_and_respects_status(): void
    {
        $super = User::factory()->create(['status' => 'active']);
        $admin = User::factory()->create(['status' => 'active']);
        $resolver = app(PlatformPermissionResolver::class);

        PlatformRoleAssignment::query()->create([
            'user_id' => $admin->id,
            'role_code' => 'platform_admin',
            'granted_by_user_id' => $super->id,
            'granted_at' => now(),
        ]);

        $this->assertTrue($resolver->hasPermission($admin, 'access_platform_panel'));
        $this->assertTrue($resolver->hasPermission($admin, 'revoke_supplier_approvals'));
        $this->assertTrue($resolver->hasPermission($admin, 'revoke_shop_approvals'));
        $this->assertFalse($resolver->hasPermission($admin, 'view_private_documents'));
        $this->assertFalse($resolver->hasPermission($admin, 'view_audit_logs'));
        $this->assertFalse($resolver->hasPermission($admin, 'manage_platform_admins'));

        // Independent direct grant for view_audit_logs must not grant view_private_documents.
        PlatformPermissionGrant::query()->create([
            'user_id' => $admin->id,
            'permission_code' => 'view_audit_logs',
            'granted_by_user_id' => $super->id,
            'granted_at' => now(),
            'grant_reason' => 'Audit review',
        ]);

        $this->assertTrue(Gate::forUser($admin)->allows('viewAuditLogs'));
        $this->assertFalse(Gate::forUser($admin)->allows('viewPrivateDocuments'));

        // Suspending the user immediately removes all effective permissions.
        $admin->update(['status' => 'suspended']);
        $this->assertFalse($resolver->hasPermission($admin, 'access_platform_panel'));
        $this->assertFalse($resolver->hasPermission($admin, 'view_audit_logs'));
    }

    public function test_disabling_role_immediately_revokes_its_permissions(): void
    {
        $super = User::factory()->create(['status' => 'active']);
        $admin = User::factory()->create(['status' => 'active']);
        $resolver = app(PlatformPermissionResolver::class);

        PlatformRoleAssignment::query()->create([
            'user_id' => $admin->id,
            'role_code' => 'platform_admin',
            'granted_by_user_id' => $super->id,
            'granted_at' => now(),
        ]);

        $this->assertTrue($resolver->hasPermission($admin, 'manage_users'));

        PlatformRole::query()->where('code', 'platform_admin')->update(['is_active' => false]);

        $this->assertFalse($resolver->hasPermission($admin, 'manage_users'));
        $this->assertFalse($resolver->hasPermission($admin, 'access_platform_panel'));
    }

    public function test_last_super_admin_cannot_be_revoked_by_another_actor(): void
    {
        $super = User::factory()->create(['status' => 'active']);
        $otherActor = User::factory()->create(['status' => 'active']);

        $superAssignment = PlatformRoleAssignment::query()->create([
            'user_id' => $super->id,
            'role_code' => 'platform_super_admin',
            'granted_at' => now(),
        ]);

        // Give another actor the super admin role, then remove access_platform_panel
        // from counting only via direct scenario: keep super1 active and verify
        // assertNotLastActiveSuperAdmin() throws ValidationException when count === 1.
        $service = app(PlatformRoleManagementService::class);
        $this->assertSame(1, $service->countActiveSuperAdmins());

        $this->assertThrows(
            fn () => DB::transaction(function () use ($service): void {
                $service->acquireSuperAdminLock();
                $service->assertNotLastActiveSuperAdmin();
            }),
            ValidationException::class,
        );

        // Self-revocation is always blocked with AuthorizationException.
        $this->assertThrows(
            fn () => $service->revokeRole($super, $superAssignment, 'Self revoke'),
            AuthorizationException::class,
        );

        // Non-super actor cannot revoke super admin assignment.
        PlatformPermissionGrant::query()->create([
            'user_id' => $otherActor->id,
            'permission_code' => 'manage_platform_admins',
            'granted_by_user_id' => $super->id,
            'granted_at' => now(),
        ]);

        $this->assertThrows(
            fn () => $service->revokeRole($otherActor, $superAssignment, 'Attempt'),
            AuthorizationException::class,
        );
    }

    public function test_role_management_blocks_assigning_role_with_unheld_permissions(): void
    {
        $super = User::factory()->create(['status' => 'active']);
        $manager = User::factory()->create(['status' => 'active']);
        $target = User::factory()->create(['status' => 'active']);

        // Create a non-super custom role holding a permission manager does NOT hold.
        PlatformRole::query()->create([
            'code' => 'custom_auditor',
            'name_ar' => 'مدقق مخصص',
            'is_system' => false,
            'is_active' => true,
        ]);

        DB::table('platform_role_permissions')->insert([
            'role_code' => 'custom_auditor',
            'permission_code' => 'view_audit_logs',
            'created_at' => now(),
        ]);

        // Manager holds manage_platform_admins directly but is NOT super admin and lacks view_audit_logs.
        PlatformPermissionGrant::query()->create([
            'user_id' => $manager->id,
            'permission_code' => 'manage_platform_admins',
            'granted_by_user_id' => $super->id,
            'granted_at' => now(),
        ]);

        $service = app(PlatformRoleManagementService::class);

        $this->assertThrows(
            fn () => $service->assignRole($manager, $target, 'custom_auditor', 'Escalation attempt'),
            AuthorizationException::class,
        );

        // Non-super manager cannot grant or revoke sensitive permissions directly.
        $this->assertThrows(
            fn () => $service->grantPermission($manager, $target, 'view_private_documents', 'Escalation'),
            AuthorizationException::class,
        );

        $superGrant = PlatformPermissionGrant::query()->create([
            'user_id' => $target->id,
            'permission_code' => 'view_audit_logs',
            'granted_by_user_id' => $super->id,
            'granted_at' => now(),
        ]);

        $this->assertThrows(
            fn () => $service->revokePermission($manager, $superGrant, 'Attempt'),
            AuthorizationException::class,
        );
    }

    public function test_role_management_protects_last_super_admin_and_blocks_escalation(): void
    {
        $super1 = User::factory()->create(['status' => 'active']);
        $super2 = User::factory()->create(['status' => 'active']);
        $admin = User::factory()->create(['status' => 'active']);
        $target = User::factory()->create(['status' => 'active']);

        $super1Assignment = PlatformRoleAssignment::query()->create([
            'user_id' => $super1->id,
            'role_code' => 'platform_super_admin',
            'granted_at' => now(),
        ]);

        PlatformRoleAssignment::query()->create([
            'user_id' => $admin->id,
            'role_code' => 'platform_admin',
            'granted_by_user_id' => $super1->id,
            'granted_at' => now(),
        ]);

        $service = app(PlatformRoleManagementService::class);

        $this->assertThrows(
            fn () => $service->assignRole($admin, $target, 'platform_super_admin', 'Attempt'),
            AuthorizationException::class,
        );

        $service->assignRole($super1, $super2, 'platform_super_admin', 'Backup super admin');
        $this->assertSame(2, $service->countActiveSuperAdmins());

        $service->revokeRole($super2, $super1Assignment, 'Rotation');
        $this->assertSame(1, $service->countActiveSuperAdmins());

        $this->assertDatabaseHas('audit_logs', [
            'action' => 'platform_role.assigned',
            'outcome' => 'succeeded',
            'actor_user_id' => $super1->id,
        ]);
    }

    public function test_audit_service_enforces_allowlist_and_blocks_forbidden_keys(): void
    {
        $actor = User::factory()->create(['status' => 'active']);
        $audit = app(AdminAuditLogService::class);

        $log = $audit->record(
            actor: $actor,
            action: 'user.updated',
            targetType: User::class,
            targetId: (string) $actor->id,
            outcome: 'succeeded',
            changes: [
                'before' => ['display_name' => 'Old', 'password' => 'secret1', 'attendance_pin_hash' => 'hash'],
                'after' => ['display_name' => 'New', 'password' => 'secret2', 'token' => 'tok'],
            ],
            allowedKeys: ['display_name', 'password', 'token', 'attendance_pin_hash'],
        );

        $this->assertSame(
            ['before' => ['display_name' => 'Old'], 'after' => ['display_name' => 'New']],
            $log->changes,
        );
    }

    public function test_audit_fallback_logs_when_database_audit_insert_fails(): void
    {
        $actor = User::factory()->create(['status' => 'active']);

        Log::shouldReceive('error')
            ->once()
            ->withArgs(fn (string $message, array $context): bool => $message === 'audit_fallback'
                && ($context['action'] ?? null) === 'platform_role.assigned'
                && ($context['outcome'] ?? null) === 'invalid_outcome_for_fallback_test');

        // Break independent connection config temporarily so DB insert fails safely.
        Config::set('database.connections.'.AdminAuditLogService::INDEPENDENT_CONNECTION, [
            'driver' => 'pgsql',
            'host' => '127.0.0.1',
            'port' => '1',
            'database' => 'invalid_db',
            'username' => 'invalid',
            'password' => 'invalid',
        ]);

        // Force invalid outcome so fallback triggers even on default connection.
        app(AdminAuditLogService::class)->recordOutsideTransaction(
            actor: $actor,
            action: 'platform_role.assigned',
            targetType: User::class,
            targetId: (string) $actor->id,
            outcome: 'invalid_outcome_for_fallback_test',
            reason: 'Simulated audit failure',
        );
    }

    public function test_private_document_view_writes_audit_log_without_leaking_content(): void
    {
        Storage::fake('talbytk_private');

        $super = User::factory()->create(['status' => 'active']);
        $target = User::factory()->create(['status' => 'active']);

        PlatformRoleAssignment::query()->create([
            'user_id' => $super->id,
            'role_code' => 'platform_super_admin',
            'granted_at' => now(),
        ]);

        $pngBytes = base64_decode(
            'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
            true,
        );

        Storage::disk('talbytk_private')->put(
            "users/{$target->id}/identity-front.enc",
            Crypt::encryptString((string) $pngBytes),
        );

        $this->actingAs($super, 'web')
            ->get("/admin/private-assets/users/{$target->id}/identity-front")
            ->assertOk();

        $audit = AuditLog::query()
            ->where('action', 'private_document.viewed')
            ->where('target_id', $target->id)
            ->first();

        $this->assertNotNull($audit);
        $this->assertSame('succeeded', $audit->outcome);
        $this->assertSame(['after' => ['document_type' => 'identity-front']], $audit->changes);
    }

    public function test_private_document_returns_503_fail_closed_when_audit_fails(): void
    {
        Storage::fake('talbytk_private');

        $super = User::factory()->create(['status' => 'active']);
        $target = User::factory()->create(['status' => 'active']);

        PlatformRoleAssignment::query()->create([
            'user_id' => $super->id,
            'role_code' => 'platform_super_admin',
            'granted_at' => now(),
        ]);

        // Put deliberately undecryptable garbage: controller MUST return 503 BEFORE decrypting
        // (never 404 from DecryptException!).
        Storage::disk('talbytk_private')->put(
            "users/{$target->id}/identity-front.enc",
            'not-valid-encrypted-payload',
        );

        AuditLog::creating(static function (): never {
            throw new RuntimeException('Audit store unavailable');
        });

        try {
            $this->actingAs($super, 'web')
                ->get("/admin/private-assets/users/{$target->id}/identity-front")
                ->assertStatus(503);
        } finally {
            AuditLog::flushEventListeners();
            AuditLog::clearBootedModels();
        }
    }
}
