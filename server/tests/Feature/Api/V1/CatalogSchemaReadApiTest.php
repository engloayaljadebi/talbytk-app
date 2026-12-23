<?php

declare(strict_types=1);

namespace Tests\Feature\Api\V1;

use App\Http\Resources\Api\V1\ProductResource;
use App\Models\Business;
use App\Models\BusinessCategory;
use App\Models\Product;
use App\Models\ProductAttribute;
use App\Models\ProductAttributeOption;
use App\Models\ProductAttributeValue;
use App\Models\ProductCategory;
use App\Models\User;
use Database\Seeders\BusinessRoleSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

final class CatalogSchemaReadApiTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        $this->seed(BusinessRoleSeeder::class);
    }

    public function test_authorized_member_can_read_active_categories_only(): void
    {
        $owner = User::factory()->create(['status' => 'active']);
        $phones = BusinessCategory::query()->create(['code' => 'phones_api', 'name_ar' => 'الهواتف', 'is_active' => true]);
        $clothes = BusinessCategory::query()->create(['code' => 'clothes_api', 'name_ar' => 'الملابس', 'is_active' => true]);
        $business = $this->makeBusinessWithMember($owner, $phones);

        $activeRoot = ProductCategory::query()->create([
            'business_category_id' => $phones->id,
            'code' => 'smartphones',
            'name_ar' => 'هواتف ذكية',
            'is_active' => true,
        ]);
        ProductCategory::query()->create([
            'business_category_id' => $phones->id,
            'code' => 'archived_cat',
            'name_ar' => 'فئة معطلة',
            'is_active' => false,
        ]);
        ProductCategory::query()->create([
            'business_category_id' => $clothes->id,
            'code' => 'jackets',
            'name_ar' => 'سترات',
            'is_active' => true,
        ]);

        Sanctum::actingAs($owner);

        $this->getJson("/api/v1/businesses/{$business->id}/product-categories")
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.id', $activeRoot->id)
            ->assertJsonPath('data.0.code', 'smartphones');
    }

    public function test_non_member_and_cross_sector_category_are_rejected(): void
    {
        $owner = User::factory()->create(['status' => 'active']);
        $outsider = User::factory()->create(['status' => 'active']);
        $phones = BusinessCategory::query()->create(['code' => 'phones_sec', 'name_ar' => 'الهواتف', 'is_active' => true]);
        $clothes = BusinessCategory::query()->create(['code' => 'clothes_sec', 'name_ar' => 'الملابس', 'is_active' => true]);
        $business = $this->makeBusinessWithMember($owner, $phones);

        $clothesCat = ProductCategory::query()->create([
            'business_category_id' => $clothes->id,
            'code' => 'pants',
            'name_ar' => 'بناطيل',
            'is_active' => true,
        ]);

        Sanctum::actingAs($outsider);
        $this->getJson("/api/v1/businesses/{$business->id}/product-categories")
            ->assertNotFound();

        Sanctum::actingAs($owner);
        $this->getJson("/api/v1/businesses/{$business->id}/product-categories/{$clothesCat->id}/attributes")
            ->assertNotFound();
    }

    public function test_attributes_endpoint_returns_scoped_active_attributes_and_options_without_n_plus_one(): void
    {
        $owner = User::factory()->create(['status' => 'active']);
        $phones = BusinessCategory::query()->create(['code' => 'phones_attr_api', 'name_ar' => 'الهواتف', 'is_active' => true]);
        $business = $this->makeBusinessWithMember($owner, $phones);
        $cat = ProductCategory::query()->create([
            'business_category_id' => $phones->id,
            'code' => 'chargers',
            'name_ar' => 'شواحن',
            'is_active' => true,
        ]);

        ProductAttribute::query()->create([
            'business_category_id' => null,
            'product_category_id' => null,
            'code' => 'warranty',
            'name_ar' => 'الضمان',
            'data_type' => 'integer',
            'is_active' => true,
            'sort_order' => 1,
        ]);
        ProductAttribute::query()->create([
            'business_category_id' => $phones->id,
            'product_category_id' => null,
            'code' => 'brand_origin',
            'name_ar' => 'المنشأ',
            'data_type' => 'text',
            'is_active' => true,
            'sort_order' => 2,
        ]);
        $watt = ProductAttribute::query()->create([
            'business_category_id' => $phones->id,
            'product_category_id' => $cat->id,
            'code' => 'wattage',
            'name_ar' => 'القدرة',
            'data_type' => 'select',
            'is_active' => true,
            'sort_order' => 3,
        ]);
        ProductAttribute::query()->create([
            'business_category_id' => $phones->id,
            'product_category_id' => $cat->id,
            'code' => 'hidden_attr',
            'name_ar' => 'معطلة',
            'data_type' => 'text',
            'is_active' => false,
        ]);

        ProductAttributeOption::query()->create([
            'attribute_id' => $watt->id,
            'code' => 'w_65',
            'label_ar' => '65W',
            'is_active' => true,
        ]);
        ProductAttributeOption::query()->create([
            'attribute_id' => $watt->id,
            'code' => 'w_old',
            'label_ar' => 'قديم',
            'is_active' => false,
        ]);

        Sanctum::actingAs($owner);

        DB::flushQueryLog();
        DB::enableQueryLog();

        $response = $this->getJson("/api/v1/businesses/{$business->id}/product-categories/{$cat->id}/attributes");
        $queryCount = count(DB::getQueryLog());
        DB::disableQueryLog();

        $response
            ->assertOk()
            ->assertJsonCount(3, 'data')
            ->assertJsonPath('data.0.scope', 'global')
            ->assertJsonPath('data.1.scope', 'business_category')
            ->assertJsonPath('data.2.scope', 'product_category')
            ->assertJsonCount(1, 'data.2.options')
            ->assertJsonPath('data.2.options.0.code', 'w_65');

        // Bounded eager-loaded queries (no N+1 per attribute/option).
        $this->assertLessThanOrEqual(8, $queryCount);
    }

    public function test_product_resource_backward_compatibility_and_optional_relations(): void
    {
        $owner = User::factory()->create(['status' => 'active']);
        $phones = BusinessCategory::query()->create(['code' => 'phones_res', 'name_ar' => 'الهواتف', 'is_active' => true]);
        $business = $this->makeBusinessWithMember($owner, $phones);
        $cat = ProductCategory::query()->create([
            'business_category_id' => $phones->id,
            'code' => 'cables',
            'name_ar' => 'كيابل',
            'is_active' => true,
        ]);
        $attr = ProductAttribute::query()->create([
            'business_category_id' => $phones->id,
            'code' => 'length_cm',
            'name_ar' => 'الطول',
            'data_type' => 'integer',
            'unit' => 'cm',
        ]);

        $product = Product::query()->create([
            'supplier_id' => $business->id,
            'name' => 'USB-C Cable',
            'category' => 'إكسسوارات قديمة',
            'product_category_id' => $cat->id,
            'price' => 15.00,
            'quantity' => 10,
            'is_available' => true,
        ]);
        $product->refresh();

        ProductAttributeValue::query()->create([
            'product_id' => $product->id,
            'attribute_id' => $attr->id,
            'value_number' => 120,
        ]);

        // Without loading optional relations, `attributes` and `product_category_name` are omitted.
        $minimal = (new ProductResource($product->load('supplier')))->resolve(Request::create('/'));
        $this->assertSame('إكسسوارات قديمة', $minimal['category']);
        $this->assertSame($cat->id, $minimal['product_category_id']);
        $this->assertArrayHasKey('version', $minimal);
        $this->assertArrayNotHasKey('attributes', $minimal);
        $this->assertArrayNotHasKey('product_category_name', $minimal);

        // Confirm source file no longer duplicates the `version` key.
        $source = (string) file_get_contents(app_path('Http/Resources/Api/V1/ProductResource.php'));
        $this->assertSame(1, substr_count($source, "'version' =>"));

        // With eager-loaded relations, `product_category_name` and `attributes` are exposed.
        $expanded = (new ProductResource(
            $product->load(['supplier', 'productCategory', 'attributeValues.attribute', 'attributeValues.option']),
        ))->resolve(Request::create('/'));

        $this->assertSame('كيابل', $expanded['product_category_name']);
        $this->assertCount(1, $expanded['attributes']);
        $this->assertSame('length_cm', $expanded['attributes'][0]['code']);
        $this->assertSame(120.0, $expanded['attributes'][0]['value']);
    }

    private function makeBusinessWithMember(User $user, BusinessCategory $sector): Business
    {
        $business = Business::query()->create(['name' => 'Test Supplier', 'status' => 'active']);
        $business->categories()->attach($sector->id, ['created_at' => now()]);
        $membership = $business->memberships()->create([
            'user_id' => $user->id,
            'status' => 'active',
            'joined_at' => now(),
        ]);
        $membership->roles()->attach('owner', ['assigned_by_membership_id' => null, 'assigned_at' => now()]);

        return $business;
    }
}
