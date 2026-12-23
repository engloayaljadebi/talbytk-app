<?php

declare(strict_types=1);

namespace Tests\Feature\Platform;

use App\Filament\Resources\Businesses\Pages\ViewBusiness;
use App\Filament\Resources\Businesses\RelationManagers\SettingsRelationManager;
use App\Models\AuditLog;
use App\Models\Business;
use App\Models\BusinessSetting;
use App\Models\PlatformRoleAssignment;
use App\Models\User;
use Database\Seeders\PlatformRbacSeeder;
use Database\Seeders\PlatformSettingsSeeder;
use Filament\Facades\Filament;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Livewire\Livewire;
use Tests\TestCase;

final class PhaseF1BusinessSettingsFilamentTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        $this->seed([
            PlatformRbacSeeder::class,
            PlatformSettingsSeeder::class,
        ]);

        Filament::setCurrentPanel(Filament::getPanel('admin'));
    }

    public function test_supervisor_can_view_business_settings_but_cannot_mutate(): void
    {
        $supervisor = $this->makeRoleUser('platform_supervisor');
        $business = Business::query()->create(['name' => 'Read Only Store', 'status' => 'active']);
        $override = BusinessSetting::query()->create([
            'business_id' => $business->id,
            'setting_key' => 'catalog.products.max_images',
            'value_json' => 9,
        ]);

        $this->actingAs($supervisor);

        Livewire::test(SettingsRelationManager::class, [
            'ownerRecord' => $business,
            'pageClass' => ViewBusiness::class,
        ])
            ->assertOk()
            ->assertCanSeeTableRecords([$override])
            ->assertTableActionHidden('setBusinessSetting')
            ->assertTableActionHidden('removeBusinessSetting', $override);
    }

    public function test_admin_can_set_and_remove_business_override_via_service_with_audit(): void
    {
        $admin = $this->makeRoleUser('platform_admin');
        $business = Business::query()->create(['name' => 'Custom Store', 'status' => 'active']);

        $this->actingAs($admin);

        // Non-overridable setting is excluded from Select options and rejected by form validation.
        Livewire::test(SettingsRelationManager::class, [
            'ownerRecord' => $business,
            'pageClass' => ViewBusiness::class,
        ])
            ->callTableAction('setBusinessSetting', data: [
                'setting_key' => 'orders.default_currency',
                'raw_value' => 'USD',
                'reason' => 'Should fail',
            ])
            ->assertHasTableActionErrors(['setting_key']);

        $this->assertDatabaseMissing('business_settings', [
            'business_id' => $business->id,
            'setting_key' => 'orders.default_currency',
        ]);

        // Valid overridable setting saved and audited.
        Livewire::test(SettingsRelationManager::class, [
            'ownerRecord' => $business,
            'pageClass' => ViewBusiness::class,
        ])
            ->callTableAction('setBusinessSetting', data: [
                'setting_key' => 'catalog.products.max_images',
                'raw_value' => '11',
                'reason' => 'VIP merchant allowance',
            ])
            ->assertNotified('تم حفظ تخصيص إعداد النشاط بنجاح');

        $override = BusinessSetting::query()
            ->where('business_id', $business->id)
            ->where('setting_key', 'catalog.products.max_images')
            ->firstOrFail();

        $this->assertSame(11, $override->value_json);
        $this->assertDatabaseHas(AuditLog::class, [
            'action' => 'business_setting.upserted',
            'actor_user_id' => $admin->id,
            'acting_on_behalf_of_business_id' => $business->id,
            'outcome' => 'succeeded',
        ]);

        // Remove override via service and verify audit.
        Livewire::test(SettingsRelationManager::class, [
            'ownerRecord' => $business,
            'pageClass' => ViewBusiness::class,
        ])
            ->callTableAction('removeBusinessSetting', record: $override, data: [
                'reason' => 'Revert to inherited value',
            ])
            ->assertNotified('تمت إزالة التخصيص والعودة للقيمة الموروثة');

        $this->assertDatabaseMissing('business_settings', ['id' => $override->id]);
        $this->assertDatabaseHas(AuditLog::class, [
            'action' => 'business_setting.deleted',
            'actor_user_id' => $admin->id,
            'acting_on_behalf_of_business_id' => $business->id,
            'outcome' => 'succeeded',
        ]);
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
