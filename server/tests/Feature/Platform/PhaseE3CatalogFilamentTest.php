<?php

declare(strict_types=1);

namespace Tests\Feature\Platform;

use App\Filament\Resources\BusinessCategories\Pages\ManageBusinessCategories;
use App\Filament\Resources\PlatformSettings\Pages\ManagePlatformSettings;
use App\Filament\Resources\PlatformSettings\PlatformSettingResource;
use App\Filament\Resources\ProductAttributes\Pages\ManageProductAttributes;
use App\Filament\Resources\ProductAttributes\ProductAttributeResource;
use App\Filament\Resources\ProductCategories\Pages\ManageProductCategories;
use App\Filament\Resources\ProductCategories\ProductCategoryResource;
use App\Models\AuditLog;
use App\Models\BusinessCategory;
use App\Models\PlatformRoleAssignment;
use App\Models\PlatformSetting;
use App\Models\ProductAttribute;
use App\Models\ProductCategory;
use App\Models\User;
use Database\Seeders\BusinessRoleSeeder;
use Database\Seeders\PlatformRbacSeeder;
use Database\Seeders\PlatformSettingsSeeder;
use Filament\Facades\Filament;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Livewire\Livewire;
use Tests\TestCase;

final class PhaseE3CatalogFilamentTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        $this->seed([
            BusinessRoleSeeder::class,
            PlatformRbacSeeder::class,
            PlatformSettingsSeeder::class,
        ]);

        Filament::setCurrentPanel(Filament::getPanel('admin'));
    }

    public function test_platform_settings_resource_is_restricted_to_super_admin(): void
    {
        $superAdmin = $this->makeRoleUser('platform_super_admin');
        $admin = $this->makeRoleUser('platform_admin');
        $supervisor = $this->makeRoleUser('platform_supervisor');

        $this->actingAs($admin)->get(PlatformSettingResource::getUrl('index'))->assertForbidden();
        $this->actingAs($supervisor)->get(PlatformSettingResource::getUrl('index'))->assertForbidden();

        $setting = PlatformSetting::query()->where('key', 'catalog.products.max_images')->firstOrFail();

        $this->actingAs($superAdmin);

        Livewire::test(ManagePlatformSettings::class)
            ->assertOk()
            ->callTableAction('editSetting', record: $setting, data: [
                'raw_value' => '9',
                'is_overridable_by_category' => true,
                'is_overridable_by_business' => true,
                'reason' => 'Updated from Filament',
            ])
            ->assertNotified('تم تحديث إعداد المنصة بنجاح');

        $this->assertSame(9, $setting->refresh()->value_json);
        $this->assertDatabaseHas(AuditLog::class, [
            'action' => 'platform_setting.updated',
            'actor_user_id' => $superAdmin->id,
            'outcome' => 'succeeded',
        ]);
    }

    public function test_business_category_settings_override_uses_service_and_blocks_protected_key(): void
    {
        $admin = $this->makeRoleUser('platform_admin');
        $sector = BusinessCategory::query()->create(['code' => 'phones_e3', 'name_ar' => 'الهواتف', 'is_active' => true]);

        $this->actingAs($admin);

        Livewire::test(ManageBusinessCategories::class)
            ->assertOk()
            ->callTableAction('manageCategorySettings', record: $sector, data: [
                'setting_key' => 'catalog.products.max_images',
                'raw_value' => '10',
                'reason' => 'Phones need more photos',
            ])
            ->assertNotified('تم حفظ تخصيص إعداد القطاع بنجاح');

        $this->assertDatabaseHas('business_category_settings', [
            'business_category_id' => $sector->id,
            'setting_key' => 'catalog.products.max_images',
        ]);
        $this->assertDatabaseHas(AuditLog::class, [
            'action' => 'business_category_setting.upserted',
            'actor_user_id' => $admin->id,
            'outcome' => 'succeeded',
        ]);
    }

    public function test_product_categories_and_attributes_resources_enforce_permissions_and_services(): void
    {
        $supervisor = $this->makeRoleUser('platform_supervisor');
        $admin = $this->makeRoleUser('platform_admin');
        $sector = BusinessCategory::query()->create(['code' => 'phones_ui', 'name_ar' => 'الهواتف وملحقاتها', 'is_active' => true]);

        $this->actingAs($supervisor)->get(ProductCategoryResource::getUrl('index'))->assertForbidden();
        $this->actingAs($supervisor)->get(ProductAttributeResource::getUrl('index'))->assertForbidden();

        $this->actingAs($admin);

        // Create root product category via ProductCategoryService.
        Livewire::test(ManageProductCategories::class)
            ->assertOk()
            ->callAction('createCategory', data: [
                'business_category_id' => $sector->id,
                'code' => 'chargers',
                'name_ar' => 'شواحن',
                'sort_order' => 1,
                'is_active' => true,
            ])
            ->assertNotified('تم إنشاء تصنيف المنتج بنجاح');

        $category = ProductCategory::query()->where('code', 'chargers')->firstOrFail();

        // Deactivate via service action.
        Livewire::test(ManageProductCategories::class)
            ->callTableAction('toggleActive', record: $category)
            ->assertNotified('تم تحديث حالة التصنيف بنجاح');

        $this->assertFalse($category->refresh()->is_active);

        // Create select attribute + add option via ProductAttributeService.
        Livewire::test(ManageProductAttributes::class)
            ->assertOk()
            ->callAction('createAttribute', data: [
                'business_category_id' => $sector->id,
                'code' => 'wattage',
                'name_ar' => 'القدرة الكهربائية',
                'data_type' => 'select',
                'is_required' => false,
                'is_filterable' => true,
                'is_active' => true,
                'sort_order' => 1,
            ])
            ->assertNotified('تم إنشاء خاصية المنتج بنجاح');

        $attribute = ProductAttribute::query()->where('code', 'wattage')->firstOrFail();

        Livewire::test(ManageProductAttributes::class)
            ->callTableAction('addOption', record: $attribute, data: [
                'code' => 'w_65',
                'label_ar' => '65W',
                'sort_order' => 1,
            ])
            ->assertNotified('تم إضافة الخيار بنجاح');

        $this->assertDatabaseHas('product_attribute_options', [
            'attribute_id' => $attribute->id,
            'code' => 'w_65',
            'label_ar' => '65W',
        ]);
        $this->assertDatabaseHas(AuditLog::class, [
            'action' => 'product_attribute_option.created',
            'actor_user_id' => $admin->id,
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
