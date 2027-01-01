<?php

declare(strict_types=1);

namespace Tests\Feature\Api\V1\Order;

use App\Http\Requests\Api\V1\Order\SubmitSupplierOrderResponseRequest;
use App\Models\Business;
use App\Models\BusinessCapability;
use App\Models\BusinessCategory;
use App\Models\BusinessMembership;
use App\Models\Product;
use App\Models\User;
use Database\Seeders\BusinessRoleSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Str;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

final class Wave4BOrderSecurityTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        $this->seed(BusinessRoleSeeder::class);
    }

    public function test_api_rejects_self_ordering_where_buyer_is_in_supplier_ids(): void
    {
        [$user, $business, $product] = $this->createBuyerSupplierSetup();
        Sanctum::actingAs($user);

        $response = $this->withHeader('Idempotency-Key', (string) Str::uuid())
            ->postJson('/api/v1/orders', [
                'buyer_business_id' => $business->id,
                'supplier_ids' => [$business->id],
                'items' => [
                    [
                        'product_id' => $product->id,
                        'quantity' => 1,
                        'expected_unit_price' => 10.00,
                        'expected_supplier_id' => $business->id,
                    ],
                ],
            ]);

        $response->assertStatus(422)
            ->assertJsonValidationErrors(['supplier_ids.0']);
    }

    public function test_api_rejects_duplicate_catalog_product_id_in_same_order(): void
    {
        [$user, $buyerBusiness, $product, $supplier] = $this->createBuyerSupplierSetup(separateSupplier: true);
        Sanctum::actingAs($user);

        $response = $this->withHeader('Idempotency-Key', (string) Str::uuid())
            ->postJson('/api/v1/orders', [
                'buyer_business_id' => $buyerBusiness->id,
                'supplier_ids' => [$supplier->id],
                'items' => [
                    [
                        'product_id' => $product->id,
                        'quantity' => 1,
                        'expected_unit_price' => 10.00,
                        'expected_supplier_id' => $supplier->id,
                    ],
                    [
                        'product_id' => $product->id,
                        'quantity' => 2,
                        'expected_unit_price' => 10.00,
                        'expected_supplier_id' => $supplier->id,
                    ],
                ],
            ]);

        $response->assertStatus(422)
            ->assertJsonValidationErrors(['items.1.product_id']);
    }

    public function test_api_rejects_excessive_item_quantity(): void
    {
        [$user, $buyerBusiness, $product, $supplier] = $this->createBuyerSupplierSetup(separateSupplier: true);
        Sanctum::actingAs($user);

        $response = $this->withHeader('Idempotency-Key', (string) Str::uuid())
            ->postJson('/api/v1/orders', [
                'buyer_business_id' => $buyerBusiness->id,
                'supplier_ids' => [$supplier->id],
                'items' => [
                    [
                        'product_id' => $product->id,
                        'quantity' => 9999999999,
                        'expected_unit_price' => 10.00,
                        'expected_supplier_id' => $supplier->id,
                    ],
                ],
            ]);

        $response->assertStatus(422)
            ->assertJsonValidationErrors(['items.0.quantity']);
    }

    public function test_supplier_response_rules_reject_excessive_quantity_and_price(): void
    {
        $request = new SubmitSupplierOrderResponseRequest;

        $validator = Validator::make([
            'items' => [
                [
                    'order_recipient_item_id' => (string) Str::uuid(),
                    'availability_status' => 'partial',
                    'available_quantity' => 100001,
                    'offered_unit_price' => 10000000000,
                ],
            ],
        ], $request->rules());

        $this->assertTrue($validator->fails());
        $this->assertArrayHasKey('items.0.available_quantity', $validator->errors()->toArray());
        $this->assertArrayHasKey('items.0.offered_unit_price', $validator->errors()->toArray());
    }

    /** @return array{0: User, 1: Business, 2: Product, 3: Business} */
    private function createBuyerSupplierSetup(bool $separateSupplier = false): array
    {
        $user = User::factory()->create(['status' => 'active']);
        $category = BusinessCategory::query()->create([
            'code' => 'ord_'.uniqid(),
            'name_ar' => 'تجارة',
            'is_active' => true,
        ]);

        BusinessCapability::query()->firstOrCreate(
            ['code' => 'supplier'],
            ['name_ar' => 'مورد'],
        );

        $buyer = Business::query()->create(['name' => 'Buyer Store', 'status' => 'active']);
        $buyer->categories()->attach($category->id);
        $membership = BusinessMembership::query()->create([
            'business_id' => $buyer->id,
            'user_id' => $user->id,
            'status' => 'active',
            'joined_at' => now(),
        ]);
        $membership->roles()->attach('owner', ['assigned_at' => now()]);

        if ($separateSupplier) {
            $supplier = Business::query()->create(['name' => 'Supplier Co', 'status' => 'active']);
            $supplier->categories()->attach($category->id);
        } else {
            $supplier = $buyer;
        }
        $supplier->capabilities()->attach('supplier', ['enabled_at' => now()]);

        $product = Product::query()->create([
            'supplier_id' => $supplier->id,
            'name' => 'Sample Product',
            'price' => 10.00,
            'quantity' => 20,
            'is_available' => true,
            'version' => 1,
        ]);

        return [$user, $buyer, $product, $supplier];
    }
}
