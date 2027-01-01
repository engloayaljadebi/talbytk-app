<?php

declare(strict_types=1);

namespace Tests\Feature\Platform;

use App\Models\AuditLog;
use App\Models\PlatformRoleAssignment;
use App\Models\User;
use App\Services\Platform\AdminUserStatusService;
use App\Services\Platform\AdminUserUpdateService;
use Database\Seeders\PlatformRbacSeeder;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;
use Tests\TestCase;

final class PhaseC1UserStatusServiceTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        $this->seed(PlatformRbacSeeder::class);
    }

    public function test_admin_can_suspend_disable_and_activate_regular_user_and_revokes_tokens_and_sessions(): void
    {
        config(['session.driver' => 'database']);

        $admin = $this->makeRoleUser('platform_admin');
        $target = User::factory()->create([
            'status' => 'active',
            'remember_token' => Str::random(60),
        ]);

        $initialRememberToken = $target->remember_token;
        $target->createToken('mobile-device');
        DB::table('sessions')->insert([
            'id' => Str::random(40),
            'user_id' => $target->id,
            'ip_address' => '127.0.0.1',
            'user_agent' => 'TestAgent',
            'payload' => base64_encode('test'),
            'last_activity' => now()->timestamp,
        ]);

        $service = app(AdminUserStatusService::class);

        // Mandatory reason check.
        $this->assertThrows(
            fn () => $service->suspend($admin, $target, '   '),
            ValidationException::class,
        );

        $suspended = $service->suspend($admin, $target, 'Policy review');
        $this->assertSame('suspended', $suspended->status);
        $this->assertNotSame($initialRememberToken, $suspended->remember_token);
        $this->assertSame(0, $suspended->tokens()->count());
        $this->assertDatabaseMissing('sessions', ['user_id' => $target->id]);

        $disabled = $service->disable($admin, $suspended, 'Confirmed violation');
        $this->assertSame('disabled', $disabled->status);

        $reactivated = $service->activate($admin, $disabled, 'Appeal approved');
        $this->assertSame('active', $reactivated->status);

        $this->assertDatabaseHas('audit_logs', [
            'action' => 'user.suspended',
            'target_id' => $target->id,
            'outcome' => 'succeeded',
        ]);
        $this->assertDatabaseHas('audit_logs', [
            'action' => 'user.disabled',
            'target_id' => $target->id,
            'outcome' => 'succeeded',
        ]);
        $this->assertDatabaseHas('audit_logs', [
            'action' => 'user.activated',
            'target_id' => $target->id,
            'outcome' => 'succeeded',
        ]);
    }

    public function test_user_cannot_change_own_status_and_non_super_cannot_target_super_admin(): void
    {
        $super = $this->makeRoleUser('platform_super_admin');
        $admin = $this->makeRoleUser('platform_admin');
        $service = app(AdminUserStatusService::class);

        $this->assertThrows(
            fn () => $service->suspend($admin, $admin, 'Self suspend'),
            AuthorizationException::class,
        );

        $this->assertThrows(
            fn () => $service->suspend($admin, $super, 'Target super'),
            AuthorizationException::class,
        );

        $this->assertThrows(
            fn () => $service->disable($admin, $super, 'Disable super'),
            AuthorizationException::class,
        );

        $this->assertSame('active', $super->refresh()->status);
    }

    public function test_last_active_super_admin_cannot_be_suspended_or_disabled(): void
    {
        $super1 = $this->makeRoleUser('platform_super_admin');
        $super2 = $this->makeRoleUser('platform_super_admin');
        $service = app(AdminUserStatusService::class);

        // Two active super admins: suspending super1 is allowed.
        $service->suspend($super2, $super1, 'Rotation');
        $this->assertSame('suspended', $super1->refresh()->status);

        // super2 is now the only active super admin: cannot be self-suspended or disabled.
        $this->assertThrows(
            fn () => $service->suspend($super2, $super2, 'Attempt last'),
            AuthorizationException::class,
        );

        // Reactivating super1 works via super2.
        $service->activate($super2, $super1, 'Restored');
        $this->assertSame('active', $super1->refresh()->status);
    }

    public function test_unauthorized_user_cannot_change_status(): void
    {
        $supervisor = $this->makeRoleUser('platform_supervisor');
        $target = User::factory()->create(['status' => 'active']);

        $this->assertThrows(
            fn () => app(AdminUserStatusService::class)->suspend($supervisor, $target, 'No perm'),
            AuthorizationException::class,
        );

        $this->assertSame('active', $target->refresh()->status);
    }

    public function test_admin_user_update_service_writes_allowlisted_audit_log(): void
    {
        $admin = $this->makeRoleUser('platform_admin');
        $target = User::factory()->create([
            'username' => 'olduser1',
            'display_name' => 'Old Name',
            'status' => 'active',
        ]);

        app(AdminUserUpdateService::class)->update($admin, $target, [
            'username' => 'newuser1',
            'display_name' => 'New Name',
            'nationality_country_code' => 'YE',
            'birth_date' => '1998-05-10',
        ]);

        $audit = AuditLog::query()
            ->where('action', 'user.updated')
            ->where('target_id', $target->id)
            ->first();

        $this->assertNotNull($audit);
        $this->assertSame('succeeded', $audit->outcome);
        $this->assertSame('olduser1', $audit->changes['before']['username']);
        $this->assertSame('newuser1', $audit->changes['after']['username']);
        $this->assertArrayNotHasKey('password', $audit->changes['after']);
    }

    private function makeRoleUser(string $roleCode): User
    {
        $user = User::factory()->create(['status' => 'active']);

        PlatformRoleAssignment::query()->create([
            'user_id' => $user->id,
            'role_code' => $roleCode,
            'granted_at' => now()->subMinute(),
        ]);

        return $user;
    }
}
