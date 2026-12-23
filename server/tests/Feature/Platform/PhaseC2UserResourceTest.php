<?php

declare(strict_types=1);

namespace Tests\Feature\Platform;

use App\Filament\Resources\Users\Pages\ManageUsers;
use App\Models\PlatformRoleAssignment;
use App\Models\User;
use Database\Seeders\PlatformRbacSeeder;
use Filament\Actions\Testing\TestAction;
use Filament\Facades\Filament;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Livewire\Livewire;
use Tests\TestCase;

final class PhaseC2UserResourceTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        $this->seed(PlatformRbacSeeder::class);
        Filament::setCurrentPanel(Filament::getPanel('admin'));
    }

    public function test_supervisor_with_view_users_can_view_but_cannot_edit_or_change_status(): void
    {
        $supervisor = $this->makeRoleUser('platform_supervisor');
        $target = User::factory()->create(['status' => 'active']);

        $this->actingAs($supervisor, 'web');

        $this->get('/admin/users')->assertOk();

        Livewire::test(ManageUsers::class)
            ->assertCanSeeTableRecords([$target])
            ->assertTableActionHidden('editAccount', $target)
            ->assertTableActionHidden('suspend', $target)
            ->assertTableActionHidden('disable', $target)
            ->assertTableActionHidden('activate', $target);
    }

    public function test_admin_can_suspend_disable_and_activate_user_from_filament(): void
    {
        $admin = $this->makeRoleUser('platform_admin');
        $target = User::factory()->create(['status' => 'active']);
        $target->createToken('mobile');

        $this->actingAs($admin, 'web');

        Livewire::test(ManageUsers::class)
            ->assertTableActionHidden('suspend', $admin)
            ->callTableAction('suspend', $target, data: ['reason' => 'Investigation'])
            ->assertHasNoTableActionErrors();

        $this->assertSame('suspended', $target->refresh()->status);
        $this->assertSame(0, $target->tokens()->count());

        Livewire::test(ManageUsers::class)
            ->callTableAction('disable', $target, data: ['reason' => 'Confirmed abuse'])
            ->assertHasNoTableActionErrors();

        $this->assertSame('disabled', $target->refresh()->status);

        Livewire::test(ManageUsers::class)
            ->callTableAction('activate', $target, data: ['reason' => 'Cleared'])
            ->assertHasNoTableActionErrors();

        $this->assertSame('active', $target->refresh()->status);
        $this->assertDatabaseHas('audit_logs', [
            'action' => 'user.suspended',
            'target_id' => $target->id,
            'outcome' => 'succeeded',
        ]);
    }

    public function test_private_document_links_are_restricted_to_view_private_documents(): void
    {
        $admin = $this->makeRoleUser('platform_admin');
        $super = $this->makeRoleUser('platform_super_admin');
        $target = User::factory()->create(['status' => 'active']);

        $this->actingAs($admin, 'web');
        Livewire::test(ManageUsers::class)
            ->mountAction(TestAction::make('view')->table($target))
            ->assertMountedActionModalDontSee('الوثائق والصور الخاصة');

        $this->actingAs($super, 'web');
        Livewire::test(ManageUsers::class)
            ->mountAction(TestAction::make('view')->table($target))
            ->assertMountedActionModalSee('الوثائق والصور الخاصة');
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
