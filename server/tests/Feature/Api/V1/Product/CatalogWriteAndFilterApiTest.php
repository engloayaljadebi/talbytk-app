<?php

declare(strict_types=1);

namespace Tests\Feature\Api\V1\Product;

use App\Models\Business;
use App\Models\BusinessCategory;
use App\Models\BusinessCategorySetting;
use App\Models\ProductAttribute;
use App\Models\ProductAttributeOption;
use App\Models\ProductCategory;
use App\Models\User;
use Database\Seeders\BusinessCapabilitySeeder;
use Database\Seeders\BusinessRoleSeeder;
use Database\Seeders\PlatformSettingsSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Str;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

final class CatalogWriteAndFilterApiTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        $this->seed([
            BusinessRoleSeeder::class,
            BusinessCapabilitySeeder::class,
            PlatformSettingsSeeder::class,
        ]);
    }

    public function test_supplier_can_publish_and_update_product_with_category_and_attributes(): void
    {
        [$owner, $business, $sector] = $this->makeSupplierInSector('phones_e4c');

        $cat = ProductCategory::query()->create([
            'business_category_id' => $sector->id,
            'code' => 'chargers',
            'name_ar' => 'شواحن',
            'is_active' => true,
        ]);
        $attr = ProductAttribute::query()->create([
            'business_category_id' => $sector->id,
            'product_category_id' => $cat->id,
            'code' => 'wattage',
            'name_ar' => 'القدرة',
            'data_type' => 'select',
            'is_filterable' => true,
            'is_active' => true,
        ]);
        $opt65 = ProductAttributeOption::query()->create([
            'attribute_id' => $attr->id,
            'code' => 'w_65',
            'label_ar' => '65W',
            'is_active' => true,
        ]);

        Sanctum::actingAs($owner);

        $createRes = $this->withHeader('Idempotency-Key', (string) Str::uuid())
            ->postJson("/api/v1/businesses/{$business->id}/products", [
                'name' => 'Fast Charger 65W',
                'product_category_id' => $cat->id,
                'price' => 25.00,
                'quantity' => 10,
                'is_available' => true,
                'attributes' => [
                    ['attribute_id' => $attr->id, 'value' => $opt65->id],
                ],
            ])
            ->assertCreated()
            ->assertJsonPath('data.category', 'شواحن')
            ->assertJsonPath('data.product_category_id', $cat->id)
            ->assertJsonPath('data.product_category_name', 'شواحن')
            ->assertJsonPath('data.attributes.0.code', 'wattage')
            ->assertJsonPath('data.attributes.0.value.code', 'w_65');

        $productId = (string) $createRes->json('data.id');
        $version = (int) $createRes->json('data.version');

        $this->putJson("/api/v1/businesses/{$business->id}/products/{$productId}", [
            'expected_version' => $version,
            'name' => 'Fast Charger 65W Pro',
            'product_category_id' => $cat->id,
            'price' => 30.00,
            'quantity' => 8,
            'is_available' => true,
            'attributes' => [
                ['attribute_id' => $attr->id, 'value' => $opt65->id],
            ],
        ])
            ->assertOk()
            ->assertJsonPath('data.name', 'Fast Charger 65W Pro')
            ->assertJsonPath('data.version', $version + 1);
    }

    public function test_require_product_category_setting_and_cross_sector_rejection(): void
    {
        [$owner, $business, $phones] = $this->makeSupplierInSector('phones_req');
        $clothes = BusinessCategory::query()->create(['code' => 'clothes_req', 'name_ar' => 'الملابس', 'is_active' => true]);
        $clothesCat = ProductCategory::query()->create([
            'business_category_id' => $clothes->id,
            'code' => 'shirts',
            'name_ar' => 'قمصان',
            'is_active' => true,
        ]);

        // Require product_category_id for this sector.
        BusinessCategorySetting::query()->create([
            'business_category_id' => $phones->id,
            'setting_key' => 'catalog.products.require_product_category',
            'value_json' => true,
        ]);

        Sanctum::actingAs($owner);

        // Missing product_category_id must fail validation.
        $this->withHeader('Idempotency-Key', (string) Str::uuid())
            ->postJson("/api/v1/businesses/{$business->id}/products", [
                'name' => 'Legacy Text Product',
                'category' => 'هواتف',
                'price' => 100,
                'quantity' => 1,
                'is_available' => true,
            ])
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['product_category_id']);

        // Cross-sector category must be rejected.
        $this->withHeader('Idempotency-Key', (string) Str::uuid())
            ->postJson("/api/v1/businesses/{$business->id}/products", [
                'name' => 'Wrong Sector Product',
                'product_category_id' => $clothesCat->id,
                'price' => 100,
                'quantity' => 1,
                'is_available' => true,
            ])
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['product_category_id']);
    }

    public function test_product_discovery_filters_by_category_and_filterable_attribute(): void
    {
        [$owner, $business, $sector] = $this->makeSupplierInSector('phones_filter');

        $catA = ProductCategory::query()->create(['business_category_id' => $sector->id, 'code' => 'cat_a', 'name_ar' => 'تصنيف أ', 'is_active' => true]);
        $catB = ProductCategory::query()->create(['business_category_id' => $sector->id, 'code' => 'cat_b', 'name_ar' => 'تصنيف ب', 'is_active' => true]);
        $attr = ProductAttribute::query()->create([
            'business_category_id' => $sector->id,
            'code' => 'storage',
            'name_ar' => 'السعة',
            'data_type' => 'select',
            'is_filterable' => true,
            'is_active' => true,
        ]);
        $opt128 = ProductAttributeOption::query()->create(['attribute_id' => $attr->id, 'code' => 'gb_128', 'label_ar' => '128GB', 'is_active' => true]);
        $opt256 = ProductAttributeOption::query()->create(['attribute_id' => $attr->id, 'code' => 'gb_256', 'label_ar' => '256GB', 'is_active' => true]);

        Sanctum::actingAs($owner);

        $p1 = $this->withHeader('Idempotency-Key', (string) Str::uuid())
            ->postJson("/api/v1/businesses/{$business->id}/products", [
                'name' => 'Phone 128',
                'product_category_id' => $catA->id,
                'price' => 150,
                'quantity' => 5,
                'is_available' => true,
                'attributes' => [['attribute_id' => $attr->id, 'value' => $opt128->id]],
            ])->assertCreated()->json('data.id');

        $this->withHeader('Idempotency-Key', (string) Str::uuid())
            ->postJson("/api/v1/businesses/{$business->id}/products", [
                'name' => 'Phone 256',
                'product_category_id' => $catB->id,
                'price' => 220,
                'quantity' => 5,
                'is_available' => true,
                'attributes' => [['attribute_id' => $attr->id, 'value' => $opt256->id]],
            ])->assertCreated();

        $this->getJson("/api/v1/products?product_category_id={$catA->id}")
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.id', $p1);

        $this->getJson("/api/v1/products?attributes[{$attr->id}]={$opt128->id}")
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.id', $p1);
    }

    /** @return array{0: User, 1: Business, 2: BusinessCategory} */
    private function makeSupplierInSector(string $sectorCode): array
    {
        $owner = User::factory()->create(['status' => 'active']);
        $sector = BusinessCategory::query()->create(['code' => $sectorCode, 'name_ar' => 'قطاع', 'is_active' => true]);
        $business = Business::query()->create(['name' => 'Supplier '.$sectorCode, 'status' => 'active']);
        $business->categories()->attach($sector->id, ['created_at' => now()]);
        $business->capabilities()->attach('supplier', ['enabled_at' => now()]);

        $membership = $business->memberships()->create([
            'user_id' => $owner->id,
            'status' => 'active',
            'joined_at' => now(),
        ]);
        $membership->roles()->attach('owner', ['assigned_by_membership_id' => null, 'assigned_at' => now()]);

        return [$owner, $business, $sector];
    }
}
