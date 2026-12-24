<?php

declare(strict_types=1);

namespace Tests\Feature\Platform;

use App\Filament\Resources\Users\Pages\ManageUsers;
use App\Models\AuditLog;
use App\Models\Business;
use App\Models\Order;
use App\Models\PlatformRoleAssignment;
use App\Models\User;
use App\Services\Platform\AdminUserDeletionService;
use Database\Seeders\PlatformRbacSeeder;
use Filament\Facades\Filament;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Validation\ValidationException;
use Livewire\Livewire;
use Tests\TestCase;

final class PhaseF7UserDeleteTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        $this->seed(PlatformRbacSeeder::class);
        Filament::setCurrentPanel(Filament::getPanel('admin'));
    }

    public function test_unused_user_can_be_soft_deleted_with_audit_and_token_revocation(): void
    {
        $admin = $this->makeRoleUser('platform_admin');
        $unused = User::factory()->create(['status' => 'active']);
        $unused->createToken('test-device');

        $this->actingAs($admin);

        Livewire::test(ManageUsers::class)
            ->callTableAction('deleteUnusedUser', record: $unused, data: [
                'reason' => 'Duplicate empty account',
            ])
            ->assertNotified('تم حذف الحساب غير المرتبط بعمليات بنجاح');

        $this->assertSoftDeleted('users', ['id' => $unused->id]);
        $this->assertSame(0, $unused->tokens()->count());
        $this->assertDatabaseHas(AuditLog::class, [
            'action' => 'user.deleted_unused',
            'actor_user_id' => $admin->id,
            'target_id' => $unused->id,
            'outcome' => 'succeeded',
        ]);
    }

    public function test_user_linked_to_orders_or_memberships_cannot_be_deleted(): void
    {
        $admin = $this->makeRoleUser('platform_admin');
        $buyer = User::factory()->create(['status' => 'active']);
        $member = User::factory()->create(['status' => 'active']);
        $business = Business::query()->create(['name' => 'Shop A', 'status' => 'active']);

        Order::query()->create([
            'user_id' => $buyer->id,
            'status' => 'pending',
            'version' => 1,
        ]);

        $business->memberships()->create([
            'user_id' => $member->id,
            'status' => 'active',
            'joined_at' => now(),
        ]);

        $service = app(AdminUserDeletionService::class);

        $this->assertThrows(
            fn () => $service->deleteUnused($admin, $buyer, 'Attempt delete buyer'),
            ValidationException::class,
        );
        $this->assertThrows(
            fn () => $service->deleteUnused($admin, $member, 'Attempt delete member'),
            ValidationException::class,
        );
        $this->assertThrows(
            fn () => $service->deleteUnused($admin, $admin, 'Attempt self delete'),
            AuthorizationException::class,
        );

        $this->assertNotSoftDeleted('users', ['id' => $buyer->id]);
        $this->assertNotSoftDeleted('users', ['id' => $member->id]);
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
