<?php

declare(strict_types=1);

namespace Tests\Feature\Platform;

use App\Models\AuditLog;
use App\Models\Business;
use App\Models\BusinessCategory;
use App\Models\PlatformRoleAssignment;
use App\Models\PlatformSetting;
use App\Models\Product;
use App\Models\User;
use App\Services\Platform\EffectiveSettingsResolver;
use App\Services\Platform\PlatformSettingsService;
use App\Services\Platform\ProductAttributeService;
use App\Services\Platform\ProductCategoryService;
use Database\Seeders\BusinessRoleSeeder;
use Database\Seeders\PlatformRbacSeeder;
use Database\Seeders\PlatformSettingsSeeder;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Validation\ValidationException;
use Tests\TestCase;

final class PhaseE2CatalogServicesTest extends TestCase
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
    }

    public function test_three_level_settings_inheritance_and_falsy_values(): void
    {
        $superAdmin = $this->makeRoleUser('platform_super_admin');
        $admin = $this->makeRoleUser('platform_admin');

        $rootSector = BusinessCategory::query()->create(['code' => 'electronics', 'name_ar' => 'إلكترونيات', 'is_active' => true]);
        $childSector = BusinessCategory::query()->create(['code' => 'phones', 'name_ar' => 'هواتف', 'parent_id' => $rootSector->id, 'is_active' => true]);
        $business = $this->makeBusinessInSector('Top Mobile', $childSector);

        $settings = app(PlatformSettingsService::class);
        $resolver = app(EffectiveSettingsResolver::class);

        // Default from platform.
        $base = $resolver->resolve('catalog.products.max_images', business: $business);
        $this->assertSame(5, $base['value']);
        $this->assertSame('platform', $base['source']);
        $this->assertFalse($base['is_overridden']);

        // Root sector override with falsy integer 0.
        $settings->setCategoryOverride($admin, $rootSector, 'catalog.products.max_images', 0, 'Root test');
        $fromRoot = $resolver->resolve('catalog.products.max_images', business: $business);
        $this->assertSame(0, $fromRoot['value']);
        $this->assertSame('business_category', $fromRoot['source']);
        $this->assertSame($rootSector->id, $fromRoot['source_id']);
        $this->assertTrue($fromRoot['is_overridden']);

        // Child sector overrides root.
        $settings->setCategoryOverride($admin, $childSector, 'catalog.products.max_images', 8, 'Child override');
        $fromChild = $resolver->resolve('catalog.products.max_images', business: $business);
        $this->assertSame(8, $fromChild['value']);
        $this->assertSame($childSector->id, $fromChild['source_id']);

        // Business overrides child.
        $settings->setBusinessOverride($admin, $business, 'catalog.products.max_images', 12, 'VIP store');
        $fromBiz = $resolver->resolve('catalog.products.max_images', business: $business);
        $this->assertSame(12, $fromBiz['value']);
        $this->assertSame('business', $fromBiz['source']);

        // Falsy boolean false preserved across resolution.
        $settings->setCategoryOverride($admin, $childSector, 'catalog.products.allow_custom_brand', false, 'Strict brand');
        $boolRes = $resolver->resolve('catalog.products.allow_custom_brand', business: $business);
        $this->assertFalse($boolRes['value']);
        $this->assertSame('business_category', $boolRes['source']);

        // Disabling overridability causes resolver to fall back to platform default.
        $settings->updatePlatformSetting($superAdmin, 'catalog.products.max_images', 4, overridableByCategory: false, overridableByBusiness: false);
        $lockedRes = $resolver->resolve('catalog.products.max_images', business: $business);
        $this->assertSame(4, $lockedRes['value']);
        $this->assertSame('platform', $lockedRes['source']);
        $this->assertFalse($lockedRes['is_overridden']);
    }

    public function test_settings_service_enforces_rbac_types_and_overridability(): void
    {
        $admin = $this->makeRoleUser('platform_admin');
        $superAdmin = $this->makeRoleUser('platform_super_admin');
        $sector = BusinessCategory::query()->create(['code' => 'retail', 'name_ar' => 'تجزئة', 'is_active' => true]);
        $business = $this->makeBusinessInSector('Retail Shop', $sector);
        $settings = app(PlatformSettingsService::class);

        // platform_admin cannot edit platform-wide settings (requires manage_platform_settings).
        $this->assertThrows(
            fn () => $settings->updatePlatformSetting($admin, 'orders.default_currency', 'USD'),
            AuthorizationException::class,
        );

        // Non-overridable setting cannot be overridden by category or business.
        $this->assertThrows(
            fn () => $settings->setCategoryOverride($admin, $sector, 'orders.default_currency', 'USD'),
            ValidationException::class,
        );
        $this->assertThrows(
            fn () => $settings->setBusinessOverride($admin, $business, 'catalog.products.allow_custom_brand', false),
            ValidationException::class,
        );

        // Wrong JSON type rejected.
        $this->assertThrows(
            fn () => $settings->updatePlatformSetting($superAdmin, 'catalog.products.max_images', 'five'),
            ValidationException::class,
        );

        // Audit log recorded for valid update.
        $settings->updatePlatformSetting($superAdmin, 'catalog.products.max_images', 7, reason: 'Platform policy');
        $this->assertDatabaseHas(AuditLog::class, [
            'action' => 'platform_setting.updated',
            'actor_user_id' => $superAdmin->id,
            'target_type' => PlatformSetting::class,
            'outcome' => 'succeeded',
        ]);
    }

    public function test_product_category_service_enforces_tree_sector_and_legacy_preservation(): void
    {
        $admin = $this->makeRoleUser('platform_admin');
        $supervisor = $this->makeRoleUser('platform_supervisor');
        $phones = BusinessCategory::query()->create(['code' => 'phones_cat', 'name_ar' => 'الهواتف', 'is_active' => true]);
        $clothes = BusinessCategory::query()->create(['code' => 'clothes_cat', 'name_ar' => 'الملابس', 'is_active' => true]);
        $phoneSupplier = $this->makeBusinessInSector('Phone Supplier', $phones);

        $service = app(ProductCategoryService::class);

        $this->assertThrows(
            fn () => $service->create($supervisor, $phones, ['code' => 'denied_cat', 'name_ar' => 'مرفوض']),
            AuthorizationException::class,
        );

        $root = $service->create($admin, $phones, ['code' => 'devices', 'name_ar' => 'أجهزة']);
        $child = $service->create($admin, $phones, ['code' => 'smartphones', 'name_ar' => 'هواتف ذكية', 'parent_id' => $root->id]);
        $clothesRoot = $service->create($admin, $clothes, ['code' => 'shirts', 'name_ar' => 'قمصان']);

        // Cycle prevented: cannot move root inside its own child.
        $this->assertThrows(
            fn () => $service->move($admin, $root, $child->id),
            ValidationException::class,
        );

        // Cross-sector move prevented.
        $this->assertThrows(
            fn () => $service->move($admin, $child, $clothesRoot->id),
            ValidationException::class,
        );

        $product = Product::query()->create([
            'supplier_id' => $phoneSupplier->id,
            'name' => 'Phone X',
            'category' => 'نص قديم',
            'price' => 250.00,
            'quantity' => 3,
            'is_available' => true,
        ]);

        // Cross-sector product assignment rejected.
        $this->assertThrows(
            fn () => $service->assignToProduct($phoneSupplier, $product, $clothesRoot),
            ValidationException::class,
        );

        // Valid assignment succeeds and keeps legacy `products.category` untouched.
        $assigned = $service->assignToProduct($phoneSupplier, $product, $child);
        $this->assertSame($child->id, $assigned->product_category_id);
        $this->assertSame('نص قديم', $assigned->category);

        // Cannot deactivate root or child while a product is attached.
        $this->assertThrows(
            fn () => $service->setActive($admin, $child, false),
            ValidationException::class,
        );
        $this->assertThrows(
            fn () => $service->setActive($admin, $root, false),
            ValidationException::class,
        );
    }

    public function test_product_attribute_service_enforces_types_multi_select_and_sector_isolation(): void
    {
        $admin = $this->makeRoleUser('platform_admin');
        $phones = BusinessCategory::query()->create(['code' => 'phones_attr', 'name_ar' => 'الهواتف', 'is_active' => true]);
        $clothes = BusinessCategory::query()->create(['code' => 'clothes_attr', 'name_ar' => 'الملابس', 'is_active' => true]);
        $supplier = $this->makeBusinessInSector('Phone Hub', $phones);

        $catService = app(ProductCategoryService::class);
        $attrService = app(ProductAttributeService::class);

        $phoneCat = $catService->create($admin, $phones, ['code' => 'handsets', 'name_ar' => 'هواتف محمولة']);
        $product = Product::query()->create([
            'supplier_id' => $supplier->id,
            'name' => 'Galaxy Test',
            'category' => 'هواتف',
            'price' => 300.00,
            'quantity' => 10,
            'is_available' => true,
        ]);
        $catService->assignToProduct($supplier, $product, $phoneCat);

        $warranty = $attrService->createAttribute($admin, [
            'business_category_id' => $phones->id,
            'product_category_id' => $phoneCat->id,
            'code' => 'warranty_months',
            'name_ar' => 'الضمان',
            'data_type' => 'integer',
            'unit' => 'month',
        ]);
        $features = $attrService->createAttribute($admin, [
            'business_category_id' => $phones->id,
            'code' => 'features',
            'name_ar' => 'المزايا',
            'data_type' => 'multi_select',
        ]);
        $otherAttr = $attrService->createAttribute($admin, [
            'business_category_id' => $clothes->id,
            'code' => 'fabric',
            'name_ar' => 'الخامة',
            'data_type' => 'select',
        ]);

        $opt5g = $attrService->createOption($admin, $features, ['code' => 'five_g', 'label_ar' => '5G']);
        $optNfc = $attrService->createOption($admin, $features, ['code' => 'nfc', 'label_ar' => 'NFC']);
        $optCotton = $attrService->createOption($admin, $otherAttr, ['code' => 'cotton', 'label_ar' => 'قطن']);

        // Reject wrong type for integer attribute.
        $this->assertThrows(
            fn () => $attrService->setProductValue($product, $warranty, '12'),
            ValidationException::class,
        );

        // Save valid integer value.
        $val = $attrService->setProductValue($product, $warranty, 12);
        $this->assertSame('12.0000', $val->value_number);

        // Multi-select rejects foreign option ID.
        $this->assertThrows(
            fn () => $attrService->setProductValue($product, $features, [$opt5g->id, $optCotton->id]),
            ValidationException::class,
        );

        // Multi-select accepts valid option IDs.
        $multiVal = $attrService->setProductValue($product, $features, [$opt5g->id, $optNfc->id]);
        $this->assertCount(2, $multiVal->multi_option_ids);

        // Cannot assign attribute from clothes sector to phone product.
        $this->assertThrows(
            fn () => $attrService->setProductValue($product, $otherAttr, $optCotton->id),
            ValidationException::class,
        );

        // Cannot deactivate attribute that already has stored values.
        $this->assertThrows(
            fn () => $attrService->updateAttribute($admin, $warranty, ['is_active' => false]),
            ValidationException::class,
        );
    }

    private function makeBusinessInSector(string $name, BusinessCategory $sector): Business
    {
        $business = Business::query()->create(['name' => $name, 'status' => 'active']);
        $business->categories()->attach($sector->id, ['created_at' => now()]);

        return $business;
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
