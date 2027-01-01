<?php

declare(strict_types=1);

namespace Tests\Feature\Api\V1\Order;

use App\Enums\Order\OrderAggregateStatus;
use App\Filament\Resources\Orders\Pages\ListOrders;
use App\Models\Business;
use App\Models\Order;
use App\Models\PlatformRoleAssignment;
use App\Models\Product;
use App\Models\User;
use App\Services\Order\OrderQueryService;
use App\Services\Order\OrderResponseComparisonQueryService;
use App\Services\Order\OrderService;
use Database\Seeders\BusinessCapabilitySeeder;
use Database\Seeders\PlatformRbacSeeder;
use Filament\Facades\Filament;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Str;
use Livewire\Livewire;
use Tests\Concerns\CreatesBuyerBusiness;
use Tests\Support\BuildsBusinessMarkets;
use Tests\TestCase;

final class OrderAggregateStatusConsistencyTest extends TestCase
{
    use BuildsBusinessMarkets;
    use CreatesBuyerBusiness;
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        $this->seed(BusinessCapabilitySeeder::class);
        $this->seed(PlatformRbacSeeder::class);
    }

    /**
     * @return array{buyer: User, order: Order}
     */
    private function createOrderFixture(): array
    {
        $market = $this->market();
        $buyer = User::factory()->create(['status' => 'active']);
        $buyerBusiness = $this->createBuyerBusinessFor($buyer);
        $buyerBusiness->categories()->attach($market->id);

        $supplier = Business::query()->create(['name' => 'Consistency Supplier', 'status' => 'active']);
        $supplier->categories()->attach($market->id);
        $supplier->capabilities()->attach('supplier', ['enabled_at' => now()->subMinute(), 'disabled_at' => null]);

        $product = Product::query()->create([
            'supplier_id' => $supplier->id,
            'name' => 'Test Item',
            'category' => '',
            'brand' => '',
            'price' => 15.00,
            'quantity' => 50,
            'is_available' => true,
            'colors' => [],
            'discount' => 0,
            'rating' => 0,
        ]);

        $order = app(OrderService::class)->create(
            $buyer,
            [
                'buyer_business_id' => $buyerBusiness->id,
                'notes' => 'Aggregate status consistency test',
                'supplier_ids' => [$supplier->id],
                'items' => [
                    [
                        'product_id' => $product->id,
                        'quantity' => 2,
                        'expected_unit_price' => 15.00,
                        'expected_supplier_id' => $supplier->id,
                    ],
                ],
            ],
            (string) Str::uuid(),
        );

        return compact('buyer', 'order');
    }

    public function test_all_order_services_expose_aggregate_status_as_consistent_string(): void
    {
        $fixture = $this->createOrderFixture();
        $buyer = $fixture['buyer'];
        $createdOrder = $fixture['order'];

        $expected = OrderAggregateStatus::PendingResponses->value;

        // 1. OrderService::create()
        $this->assertIsString($createdOrder->aggregate_status);
        $this->assertSame($expected, $createdOrder->aggregate_status);
        $this->assertSame('pending', $createdOrder->status);

        // 2. OrderQueryService::forUser()
        $listed = app(OrderQueryService::class)->forUser($buyer)->firstWhere('id', $createdOrder->id);
        $this->assertNotNull($listed);
        $this->assertIsString($listed->aggregate_status);
        $this->assertSame($expected, $listed->aggregate_status);

        // 3. OrderQueryService::forUserPaginated()
        $paginated = app(OrderQueryService::class)->forUserPaginated($buyer, 20);
        $paginatedOrder = collect($paginated->items())->firstWhere('id', $createdOrder->id);
        $this->assertNotNull($paginatedOrder);
        $this->assertIsString($paginatedOrder->aggregate_status);
        $this->assertSame($expected, $paginatedOrder->aggregate_status);

        // 4. OrderResponseComparisonQueryService::forUser()
        $comparison = app(OrderResponseComparisonQueryService::class)->forUser($buyer, (string) $createdOrder->id);
        $this->assertIsString($comparison->aggregate_status);
        $this->assertSame($expected, $comparison->aggregate_status);
    }

    public function test_filament_orders_list_removes_misleading_status_filter_and_renders_order(): void
    {
        $fixture = $this->createOrderFixture();
        $order = $fixture['order'];

        $supervisor = User::factory()->create(['status' => 'active']);
        PlatformRoleAssignment::query()->create([
            'user_id' => $supervisor->id,
            'role_code' => 'platform_supervisor',
            'granted_at' => now()->subMinute(),
        ]);

        Filament::setCurrentPanel(Filament::getPanel('admin'));
        $this->actingAs($supervisor);

        $component = Livewire::test(ListOrders::class)
            ->assertOk()
            ->assertCanSeeTableRecords([$order]);

        $this->assertNull($component->instance()->getTable()->getFilter('status'));
        $this->assertSame([], $component->instance()->getTable()->getFilters());
    }
}
