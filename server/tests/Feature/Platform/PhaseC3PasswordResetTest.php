<?php

declare(strict_types=1);

namespace Tests\Feature\Platform;

use App\Filament\Resources\Users\Pages\ManageUsers;
use App\Models\AuditLog;
use App\Models\PlatformPermissionGrant;
use App\Models\PlatformRoleAssignment;
use App\Models\User;
use App\Services\Platform\AdminPasswordResetService;
use Database\Seeders\PlatformRbacSeeder;
use Filament\Facades\Filament;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Config;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Schema;
use Illuminate\Validation\ValidationException;
use Livewire\Livewire;
use Tests\TestCase;

final class PhaseC3PasswordResetTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        $this->seed(PlatformRbacSeeder::class);
        Filament::setCurrentPanel(Filament::getPanel('admin'));
    }

    public function test_admin_rotates_password_revokes_tokens_sessions_and_audits_without_secret_leak(): void
    {
        Config::set('session.driver', 'database');
        Config::set('session.table', 'sessions');

        $admin = $this->makeRoleUser('platform_admin');
        $target = User::factory()->create([
            'status' => 'active',
            'password' => 'OldPassword#2026',
            'remember_token' => 'old-remember-token',
        ]);

        $plainToken = $target->createToken('mobile-device')->plainTextToken;

        if (Schema::hasTable('sessions')) {
            DB::table('sessions')->insert([
                'id' => 'sess-c3-test-1',
                'user_id' => $target->id,
                'ip_address' => '127.0.0.1',
                'user_agent' => 'PHPUnit',
                'payload' => 'test',
                'last_activity' => time(),
            ]);
        }

        $newPassword = 'NewStrongPassword#2026';

        $this->actingAs($admin);

        Livewire::test(ManageUsers::class)
            ->callTableAction('resetPassword', record: $target, data: [
                'new_password' => $newPassword,
                'new_password_confirmation' => $newPassword,
                'reason' => 'Account compromise recovery',
            ])
            ->assertNotified('تم تدوير كلمة المرور وإلغاء الرموز بنجاح');

        $target->refresh();

        $this->assertTrue(Hash::check($newPassword, $target->password));
        $this->assertFalse(Hash::check('OldPassword#2026', $target->password));
        $this->assertNotSame('old-remember-token', $target->remember_token);
        $this->assertSame(0, $target->tokens()->count());

        // Forget web guard from actingAs($admin) so Sanctum must evaluate the revoked bearer token.
        $this->app['auth']->forgetGuards();

        // Old Sanctum bearer token must now be rejected with 401.
        $this->withHeader('Authorization', 'Bearer '.$plainToken)
            ->getJson('/api/v1/auth/me')
            ->assertUnauthorized();

        if (Schema::hasTable('sessions')) {
            $this->assertDatabaseMissing('sessions', ['id' => 'sess-c3-test-1']);
        }

        $audit = AuditLog::query()
            ->where('action', 'user.password_rotated')
            ->where('target_id', $target->id)
            ->firstOrFail();

        $this->assertSame($admin->id, $audit->actor_user_id);
        $this->assertSame('succeeded', $audit->outcome);
        $this->assertSame('database', $audit->changes['after']['session_driver'] ?? null);
        $this->assertSame('database_deleted', $audit->changes['after']['session_revocation'] ?? null);

        $encodedChanges = json_encode($audit->changes, JSON_THROW_ON_ERROR);
        $this->assertStringNotContainsString($newPassword, $encodedChanges);
        $this->assertStringNotContainsString('OldPassword#2026', $encodedChanges);
        $this->assertStringNotContainsString($target->password, $encodedChanges);
    }

    public function test_unsupported_session_driver_does_not_claim_sessions_deleted(): void
    {
        Config::set('session.driver', 'redis');

        $admin = $this->makeRoleUser('platform_admin');
        $target = User::factory()->create(['status' => 'active']);

        app(AdminPasswordResetService::class)->rotate(
            $admin,
            $target,
            'ValidNewPass#2026',
            'Redis driver check',
        );

        $audit = AuditLog::query()
            ->where('action', 'user.password_rotated')
            ->where('target_id', $target->id)
            ->firstOrFail();

        $this->assertSame('redis', $audit->changes['after']['session_driver'] ?? null);
        $this->assertSame('unsupported_driver', $audit->changes['after']['session_revocation'] ?? null);
        $this->assertNull($audit->changes['after']['deleted_sessions'] ?? null);
    }

    public function test_partial_permissions_self_reset_and_super_admin_guards(): void
    {
        $superAdmin1 = $this->makeRoleUser('platform_super_admin');
        $superAdmin2 = $this->makeRoleUser('platform_super_admin');
        $admin = $this->makeRoleUser('platform_admin');
        $target = User::factory()->create(['status' => 'active']);
        $service = app(AdminPasswordResetService::class);

        $onlyManage = $this->makeUserWithGrants($superAdmin1, ['access_platform_panel', 'manage_users']);
        $onlySuspend = $this->makeUserWithGrants($superAdmin1, ['access_platform_panel', 'suspend_users']);

        // manage_users alone denied.
        $this->assertThrows(
            fn () => $service->rotate($onlyManage, $target, 'ValidPass#12345', 'Missing suspend'),
            AuthorizationException::class,
        );

        // suspend_users alone denied.
        $this->assertThrows(
            fn () => $service->rotate($onlySuspend, $target, 'ValidPass#12345', 'Missing manage'),
            AuthorizationException::class,
        );

        // Super admin self-reset denied.
        $this->assertThrows(
            fn () => $service->rotate($superAdmin1, $superAdmin1, 'ValidPass#12345', 'Self reset'),
            AuthorizationException::class,
        );

        // platform_admin cannot rotate super_admin password.
        $this->assertThrows(
            fn () => $service->rotate($admin, $superAdmin1, 'ValidPass#12345', 'Escalation attempt'),
            AuthorizationException::class,
        );

        // Weak password and blank reason rejected.
        $this->assertThrows(
            fn () => $service->rotate($admin, $target, 'short', 'Weak password'),
            ValidationException::class,
        );
        $this->assertThrows(
            fn () => $service->rotate($admin, $target, 'ValidPass#12345', '   '),
            ValidationException::class,
        );

        // Super admin CAN rotate another super admin's password.
        $service->rotate($superAdmin1, $superAdmin2, 'ValidPass#12345', 'Peer recovery');
        $this->assertTrue(Hash::check('ValidPass#12345', $superAdmin2->refresh()->password));

        // Filament hides resetPassword action from platform_admin when viewing super_admin.
        $this->actingAs($admin);
        Livewire::test(ManageUsers::class)
            ->assertTableActionHidden('resetPassword', $superAdmin1)
            ->assertTableActionVisible('resetPassword', $target);
    }

    public function test_audit_failure_rolls_back_password_and_token_changes(): void
    {
        $admin = $this->makeRoleUser('platform_admin');
        $target = User::factory()->create([
            'status' => 'active',
            'password' => 'OriginalPass#2026',
            'remember_token' => 'orig-rem-token',
        ]);
        $target->createToken('keep-me');

        // Force AuditLog insert to throw inside the transaction.
        AuditLog::creating(static function (): bool {
            throw new \RuntimeException('Simulated audit storage outage');
        });

        try {
            $this->assertThrows(
                fn () => app(AdminPasswordResetService::class)->rotate(
                    $admin,
                    $target,
                    'ShouldRollback#2026',
                    'Rollback test',
                ),
                \RuntimeException::class,
            );
        } finally {
            AuditLog::flushEventListeners();
        }

        $target->refresh();
        $this->assertTrue(Hash::check('OriginalPass#2026', $target->password));
        $this->assertSame('orig-rem-token', $target->remember_token);
        $this->assertSame(1, $target->tokens()->count());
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

    /** @param list<string> $permissions */
    private function makeUserWithGrants(User $granter, array $permissions): User
    {
        $user = User::factory()->create(['status' => 'active']);

        foreach ($permissions as $code) {
            PlatformPermissionGrant::query()->create([
                'user_id' => $user->id,
                'permission_code' => $code,
                'granted_by_user_id' => $granter->id,
                'granted_at' => now()->subMinute(),
            ]);
        }

        return $user;
    }
}
