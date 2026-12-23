<?php

declare(strict_types=1);

namespace Tests\Feature\Platform;

use App\Models\Business;
use App\Models\BusinessCategory;
use App\Models\BusinessCategorySetting;
use App\Models\BusinessSetting;
use App\Models\PlatformPermission;
use App\Models\PlatformRoleAssignment;
use App\Models\PlatformSetting;
use App\Models\Product;
use App\Models\ProductAttribute;
use App\Models\ProductAttributeOption;
use App\Models\ProductAttributeValue;
use App\Models\ProductCategory;
use App\Models\User;
use App\Services\Platform\PlatformPermissionResolver;
use Database\Seeders\BusinessRoleSeeder;
use Database\Seeders\PlatformRbacSeeder;
use Database\Seeders\PlatformSettingsSeeder;
use Illuminate\Database\QueryException;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

final class PhaseE1CatalogSchemaTest extends TestCase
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

    public function test_settings_seeder_is_idempotent_and_preserves_admin_edits(): void
    {
        $setting = PlatformSetting::query()
            ->where('key', 'catalog.products.max_images')
            ->firstOrFail();

        $setting->update(['value_json' => 12]);

        $this->seed(PlatformSettingsSeeder::class);

        $this->assertSame(12, $setting->refresh()->value_json);
        $this->assertSame(5, PlatformSetting::query()->count());
    }

    public function test_settings_tables_enforce_unique_keys_and_fk_constraints(): void
    {
        $sector = $this->makeSector('phones', 'الهواتف وملحقاتها');
        $business = Business::query()->create(['name' => 'Phone Store', 'status' => 'active']);

        BusinessCategorySetting::query()->create([
            'business_category_id' => $sector->id,
            'setting_key' => 'catalog.products.max_images',
            'value_json' => 8,
        ]);

        // Duplicate override for same sector + key must fail.
        $this->expectQueryFailure(fn () => BusinessCategorySetting::query()->create([
            'business_category_id' => $sector->id,
            'setting_key' => 'catalog.products.max_images',
            'value_json' => 10,
        ]));

        // Unknown setting key must fail FK.
        $this->expectQueryFailure(fn () => BusinessSetting::query()->create([
            'business_id' => $business->id,
            'setting_key' => 'unknown.setting.key',
            'value_json' => true,
        ]));

        // Valid business override succeeds and duplicates fail.
        BusinessSetting::query()->create([
            'business_id' => $business->id,
            'setting_key' => 'catalog.products.max_images',
            'value_json' => 15,
        ]);

        $this->expectQueryFailure(fn () => BusinessSetting::query()->create([
            'business_id' => $business->id,
            'setting_key' => 'catalog.products.max_images',
            'value_json' => 20,
        ]));

        $this->assertSame(1, $sector->settings()->count());
        $this->assertSame(1, $business->settings()->count());
    }

    public function test_product_categories_and_attributes_prevent_cross_sector_leaks(): void
    {
        $phones = $this->makeSector('phones_sector', 'الهواتف');
        $clothes = $this->makeSector('clothes_sector', 'الملابس');

        $phoneRoot = ProductCategory::query()->create([
            'business_category_id' => $phones->id,
            'code' => 'smartphones',
            'name_ar' => 'الهواتف الذكية',
        ]);

        // Child product category in clothes sector cannot point to parent in phones sector.
        $this->expectQueryFailure(fn () => ProductCategory::query()->create([
            'business_category_id' => $clothes->id,
            'parent_id' => $phoneRoot->id,
            'code' => 'shirts',
            'name_ar' => 'قمصان',
        ]));

        // Product attribute cannot reference product_category without business_category.
        $this->expectQueryFailure(fn () => ProductAttribute::query()->create([
            'business_category_id' => null,
            'product_category_id' => $phoneRoot->id,
            'code' => 'storage',
            'name_ar' => 'السعة',
            'data_type' => 'select',
        ]));

        // Product attribute in clothes sector cannot reference product_category in phones sector.
        $this->expectQueryFailure(fn () => ProductAttribute::query()->create([
            'business_category_id' => $clothes->id,
            'product_category_id' => $phoneRoot->id,
            'code' => 'size',
            'name_ar' => 'المقاس',
            'data_type' => 'select',
        ]));

        // NULLS NOT DISTINCT blocks duplicate global attribute codes (both scope cols NULL).
        ProductAttribute::query()->create([
            'business_category_id' => null,
            'product_category_id' => null,
            'code' => 'warranty_months',
            'name_ar' => 'مدة الضمان',
            'data_type' => 'integer',
            'unit' => 'month',
        ]);

        $this->expectQueryFailure(fn () => ProductAttribute::query()->create([
            'business_category_id' => null,
            'product_category_id' => null,
            'code' => 'warranty_months',
            'name_ar' => 'مدة الضمان مكررة',
            'data_type' => 'integer',
        ]));
    }

    public function test_attribute_values_enforce_option_ownership_and_single_value_column(): void
    {
        $phones = $this->makeSector('phones_vals', 'الهواتف');
        $business = Business::query()->create(['name' => 'Mobile Hub', 'status' => 'active']);
        $legacyProduct = Product::query()->create([
            'supplier_id' => $business->id,
            'name' => 'Legacy Phone',
            'category' => 'هواتف قديمة',
            'price' => 100.00,
            'quantity' => 5,
            'is_available' => true,
        ]);

        $this->assertNull($legacyProduct->product_category_id);
        $this->assertSame('هواتف قديمة', $legacyProduct->category);

        $storage = ProductAttribute::query()->create([
            'business_category_id' => $phones->id,
            'code' => 'storage',
            'name_ar' => 'السعة',
            'data_type' => 'select',
        ]);
        $color = ProductAttribute::query()->create([
            'business_category_id' => $phones->id,
            'code' => 'finish_color',
            'name_ar' => 'اللون',
            'data_type' => 'select',
        ]);

        $opt128 = ProductAttributeOption::query()->create([
            'attribute_id' => $storage->id,
            'code' => 'gb_128',
            'label_ar' => '128GB',
        ]);
        $optBlack = ProductAttributeOption::query()->create([
            'attribute_id' => $color->id,
            'code' => 'black',
            'label_ar' => 'أسود',
        ]);

        // Option from color attribute cannot be stored for storage attribute.
        $this->expectQueryFailure(fn () => ProductAttributeValue::query()->create([
            'product_id' => $legacyProduct->id,
            'attribute_id' => $storage->id,
            'option_id' => $optBlack->id,
        ]));

        // Setting two value columns simultaneously violates single-value CHECK.
        $this->expectQueryFailure(fn () => ProductAttributeValue::query()->create([
            'product_id' => $legacyProduct->id,
            'attribute_id' => $storage->id,
            'option_id' => $opt128->id,
            'value_text' => '128GB',
        ]));

        // Setting zero value columns violates single-value CHECK.
        $this->expectQueryFailure(fn () => ProductAttributeValue::query()->create([
            'product_id' => $legacyProduct->id,
            'attribute_id' => $storage->id,
        ]));

        // Valid option saves cleanly and links via Eloquent relations.
        ProductAttributeValue::query()->create([
            'product_id' => $legacyProduct->id,
            'attribute_id' => $storage->id,
            'option_id' => $opt128->id,
        ]);

        $this->assertSame(1, $legacyProduct->attributeValues()->count());
        $this->assertSame('128GB', $legacyProduct->attributeValues()->firstOrFail()->option->label_ar);
    }

    public function test_new_rbac_permissions_are_isolated_correctly(): void
    {
        $this->assertTrue((bool) PlatformPermission::query()->where('code', 'manage_platform_settings')->value('is_sensitive'));
        $this->assertFalse((bool) PlatformPermission::query()->where('code', 'manage_product_catalog_schema')->value('is_sensitive'));

        $resolver = app(PlatformPermissionResolver::class);
        $superAdmin = $this->makeRoleUser('platform_super_admin');
        $admin = $this->makeRoleUser('platform_admin');
        $supervisor = $this->makeRoleUser('platform_supervisor');
        $regularUser = User::factory()->create(['status' => 'active']);

        $this->assertTrue($resolver->hasPermission($superAdmin, 'manage_platform_settings'));
        $this->assertTrue($resolver->hasPermission($superAdmin, 'manage_product_catalog_schema'));

        $this->assertFalse($resolver->hasPermission($admin, 'manage_platform_settings'));
        $this->assertTrue($resolver->hasPermission($admin, 'manage_product_catalog_schema'));

        $this->assertFalse($resolver->hasPermission($supervisor, 'manage_platform_settings'));
        $this->assertFalse($resolver->hasPermission($supervisor, 'manage_product_catalog_schema'));

        $this->assertFalse($resolver->hasPermission($regularUser, 'manage_platform_settings'));
        $this->assertFalse($resolver->hasPermission($regularUser, 'manage_product_catalog_schema'));
    }

    private function expectQueryFailure(callable $callback): void
    {
        $failed = false;

        try {
            DB::transaction(static fn () => $callback());
        } catch (QueryException) {
            $failed = true;
        }

        $this->assertTrue($failed, 'Expected PostgreSQL QueryException was not thrown.');
    }

    private function makeSector(string $code, string $nameAr): BusinessCategory
    {
        return BusinessCategory::query()->create([
            'code' => $code,
            'name_ar' => $nameAr,
            'is_active' => true,
            'sort_order' => 0,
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
