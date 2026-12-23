<?php

declare(strict_types=1);

namespace Tests\Feature\Platform;

use App\Filament\Pages\ReferenceDataPage;
use App\Models\PlatformRoleAssignment;
use App\Models\User;
use Database\Seeders\BusinessCapabilitySeeder;
use Database\Seeders\BusinessRoleSeeder;
use Database\Seeders\PlatformRbacSeeder;
use Filament\Facades\Filament;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

final class PhaseF5ReferenceDataPageTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        $this->seed([
            BusinessCapabilitySeeder::class,
            BusinessRoleSeeder::class,
            PlatformRbacSeeder::class,
        ]);

        Filament::setCurrentPanel(Filament::getPanel('admin'));
    }

    public function test_regular_user_cannot_access_reference_data_page(): void
    {
        $user = User::factory()->create(['status' => 'active']);

        $this->actingAs($user)
            ->get(ReferenceDataPage::getUrl())
            ->assertForbidden();
    }

    public function test_authorized_admin_can_view_reference_tables(): void
    {
        $supervisor = User::factory()->create(['status' => 'active']);
        PlatformRoleAssignment::query()->create([
            'user_id' => $supervisor->id,
            'role_code' => 'platform_supervisor',
            'granted_at' => now()->subMinute(),
        ]);

        $this->actingAs($supervisor)
            ->get(ReferenceDataPage::getUrl())
            ->assertOk()
            ->assertSee('supplier')
            ->assertSee('owner')
            ->assertSee('supplier_approval');
    }
}
