<?php

namespace Tests\Feature\Api\V1\Order;

use App\Actions\Order\SelectOrderSupplierResponsesAction;
use App\Actions\Order\SubmitSupplierOrderResponseAction;
use App\Models\Business;
use App\Models\Order;
use App\Models\OrderRecipient;
use App\Models\Product;
use App\Models\User;
use App\Services\Order\OrderService;
use Database\Seeders\BusinessCapabilitySeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Str;
use Laravel\Sanctum\Sanctum;
use Tests\Concerns\CreatesBuyerBusiness;
use Tests\Support\BuildsBusinessMarkets;
use Tests\TestCase;

class SupplierOrderFulfillmentLifecycleTest extends TestCase
{
    use BuildsBusinessMarkets;
    use CreatesBuyerBusiness;
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        $this->seed(BusinessCapabilitySeeder::class);
    }

    public function test_supplier_can_complete_full_fulfillment_lifecycle(): void
    {
        [
            $buyer,
            $member,
            $supplier,
            $order,
            $recipient,
            $responseItemId,
        ] = $this->fixture();

        app(SelectOrderSupplierResponsesAction::class)->execute(
            $buyer,
            (string) $order->id,
            [
                'expected_version' => 1,
                'selections' => [
                    [
                        'order_recipient_item_response_id' => $responseItemId,
                        'selected_quantity' => 1,
                    ],
                ],
            ],
        );

        $this->assertSame(
            2,
            (int) $recipient->fresh()->fulfillment_version,
        );

        $this->actAs($member);

        $transitions = [
            [2, 'preparing', 3],
            [3, 'ready_for_delivery', 4],
            [4, 'out_for_delivery', 5],
            [5, 'delivered', 6],
        ];

        foreach ($transitions as [$expected, $status, $version]) {
            $this
                ->patchJson(
                    $this->endpoint($supplier, $recipient),
                    [
                        'expected_version' => $expected,
                        'status' => $status,
                    ],
                )
                ->assertOk()
                ->assertJsonPath(
                    'data.fulfillment_status',
                    $status,
                )
                ->assertJsonPath(
                    'data.fulfillment_version',
                    $version,
                );
        }

        $recipient->refresh();

        $this->assertSame(
            'delivered',
            $recipient->fulfillment_status->value,
        );

        $this->assertSame(
            6,
            (int) $recipient->fulfillment_version,
        );

        $history = $recipient
            ->fulfillmentHistory()
            ->orderBy('created_at')
            ->orderBy('id')
            ->get();

        $this->assertCount(4, $history);

        $this->assertSame(
            [
                ['confirmed', 'preparing'],
                ['preparing', 'ready_for_delivery'],
                ['ready_for_delivery', 'out_for_delivery'],
                ['out_for_delivery', 'delivered'],
            ],
            $history
                ->map(
                    static fn ($row): array => [
                        $row->from_status->value,
                        $row->to_status->value,
                    ],
                )
                ->all(),
        );

        $this
            ->patchJson(
                $this->endpoint($supplier, $recipient),
                [
                    'expected_version' => 6,
                    'status' => 'preparing',
                ],
            )
            ->assertConflict();

        $recipient->refresh();

        $this->assertSame(
            6,
            (int) $recipient->fulfillment_version,
        );

        $this->assertSame(
            4,
            $recipient->fulfillmentHistory()->count(),
        );

        $this->assertDatabaseHas(
            'order_item_selections',
            [
                'order_recipient_item_response_id' => $responseItemId,
                'selected_quantity' => 1,
            ],
        );
    }

    public function test_two_suppliers_progress_independently(): void
    {
        $buyer = User::factory()->create();
        $this->joinMarket($buyer, $this->market());

        $memberA = User::factory()->create();
        $memberB = User::factory()->create();

        $supplierA = $this->createSupplier(
            'Lifecycle supplier A',
            $memberA,
        );

        $supplierB = $this->createSupplier(
            'Lifecycle supplier B',
            $memberB,
        );

        $productA = $this->createProduct(
            $supplierA,
            (string) Str::uuid(),
            'Lifecycle product A',
        );

        $productB = $this->createProduct(
            $supplierB,
            (string) Str::uuid(),
            'Lifecycle product B',
        );

        $order = app(OrderService::class)->create(
            $buyer,
            [
                'buyer_business_id' => $this->createBuyerBusinessFor($buyer)->id,
                'notes' => 'Independent supplier fulfillment',
                'supplier_ids' => [$supplierA->id, $supplierB->id],
                'items' => [
                    [
                        'product_id' => $productA->id,
                        'quantity' => 2,
                        'expected_unit_price' => (float) $productA->price,
                        'expected_supplier_id' => $supplierA->id,
                    ],
                    [
                        'product_id' => $productB->id,
                        'quantity' => 2,
                        'expected_unit_price' => (float) $productB->price,
                        'expected_supplier_id' => $supplierB->id,
                    ],
                ],
            ],
            (string) Str::uuid(),
        );

        $recipients = OrderRecipient::query()
            ->where('order_id', $order->id)
            ->with('items')
            ->get()
            ->keyBy('supplier_id');

        $recipientA = $recipients->get($supplierA->id);
        $recipientB = $recipients->get($supplierB->id);

        $this->assertNotNull($recipientA);
        $this->assertNotNull($recipientB);

        $responseItemA = $this->submitResponse(
            $supplierA,
            $recipientA,
            $productA->id,
        );

        $responseItemB = $this->submitResponse(
            $supplierB,
            $recipientB,
            $productB->id,
        );

        app(SelectOrderSupplierResponsesAction::class)->execute(
            $buyer,
            (string) $order->id,
            [
                'expected_version' => 1,
                'selections' => [
                    [
                        'order_recipient_item_response_id' => $responseItemA,
                        'selected_quantity' => 1,
                    ],
                    [
                        'order_recipient_item_response_id' => $responseItemB,
                        'selected_quantity' => 1,
                    ],
                ],
            ],
        );

        $this->assertSame(
            2,
            (int) $recipientA->fresh()->fulfillment_version,
        );

        $this->assertSame(
            2,
            (int) $recipientB->fresh()->fulfillment_version,
        );

        $this->actAs($memberA);

        $this
            ->patchJson(
                $this->endpoint($supplierA, $recipientA),
                [
                    'expected_version' => 2,
                    'status' => 'preparing',
                ],
            )
            ->assertOk();

        $this->actAs($memberB);

        $this
            ->patchJson(
                $this->endpoint($supplierB, $recipientB),
                [
                    'expected_version' => 2,
                    'status' => 'preparing',
                ],
            )
            ->assertOk();

        $this->actAs($memberA);

        $this
            ->patchJson(
                $this->endpoint($supplierA, $recipientA),
                [
                    'expected_version' => 3,
                    'status' => 'ready_for_delivery',
                ],
            )
            ->assertOk();

        $recipientA->refresh();
        $recipientB->refresh();

        $this->assertSame(
            'ready_for_delivery',
            $recipientA->fulfillment_status->value,
        );

        $this->assertSame(
            4,
            (int) $recipientA->fulfillment_version,
        );

        $this->assertSame(
            'preparing',
            $recipientB->fulfillment_status->value,
        );

        $this->assertSame(
            3,
            (int) $recipientB->fulfillment_version,
        );

        $this->actAs($buyer);

        $this
            ->getJson(
                "/api/v1/orders/{$order->id}/supplier-responses",
            )
            ->assertOk()
            ->assertJsonPath(
                'data.aggregate_status',
                'in_fulfillment',
            );

        $this->actAs($memberA);

        $this
            ->patchJson(
                $this->endpoint($supplierA, $recipientA),
                [
                    'expected_version' => 4,
                    'status' => 'out_for_delivery',
                ],
            )
            ->assertOk();

        $this
            ->patchJson(
                $this->endpoint($supplierA, $recipientA),
                [
                    'expected_version' => 5,
                    'status' => 'delivered',
                ],
            )
            ->assertOk();

        $this->actAs($buyer);

        $this
            ->getJson(
                "/api/v1/orders/{$order->id}/supplier-responses",
            )
            ->assertOk()
            ->assertJsonPath(
                'data.aggregate_status',
                'partially_completed',
            );

        $this->actAs($memberB);

        $this
            ->patchJson(
                $this->endpoint($supplierB, $recipientB),
                [
                    'expected_version' => 3,
                    'status' => 'ready_for_delivery',
                ],
            )
            ->assertOk();

        $this
            ->patchJson(
                $this->endpoint($supplierB, $recipientB),
                [
                    'expected_version' => 4,
                    'status' => 'out_for_delivery',
                ],
            )
            ->assertOk();

        $this
            ->patchJson(
                $this->endpoint($supplierB, $recipientB),
                [
                    'expected_version' => 5,
                    'status' => 'delivered',
                ],
            )
            ->assertOk();

        $this->actAs($buyer);

        $this
            ->getJson(
                "/api/v1/orders/{$order->id}/supplier-responses",
            )
            ->assertOk()
            ->assertJsonPath(
                'data.aggregate_status',
                'partially_completed',
            );

        $recipientA->refresh();
        $recipientB->refresh();

        $this->assertSame(
            'delivered',
            $recipientA->fulfillment_status->value,
        );

        $this->assertSame(
            'delivered',
            $recipientB->fulfillment_status->value,
        );

        /*
         * Supplier fulfillment advances Recipient-local versions only.
         * The Order version remains the customer selection concurrency token.
         */
        $this->assertSame(
            2,
            (int) $order->fresh()->version,
        );
    }

    public function test_distributed_quantities_preserve_completed_supplier_and_remaining_quantity(): void
    {
        $this->markTestSkipped(
            'Blocked by existing order_item_selections UNIQUE(order_item_id); no migration is permitted in this phase.',
        );

        $buyer = User::factory()->create();
        $this->joinMarket($buyer, $this->market());

        $memberA = User::factory()->create();
        $memberB = User::factory()->create();

        $supplierA = $this->createSupplier('Distributed supplier A', $memberA);
        $supplierB = $this->createSupplier('Distributed supplier B', $memberB);

        $product = $this->createProduct(
            $supplierA,
            (string) Str::uuid(),
            'Distributed quantity product',
        );

        $order = app(OrderService::class)->create(
            $buyer,
            [
                'buyer_business_id' => $this->createBuyerBusinessFor($buyer)->id,
                'notes' => 'Distribute 100 units across suppliers',
                'supplier_ids' => [$supplierA->id, $supplierB->id],
                'items' => [
                    [
                        'product_id' => $product->id,
                        'quantity' => 100,
                        'expected_unit_price' => (float) $product->price,
                        'expected_supplier_id' => $supplierA->id,
                    ],
                ],
            ],
            (string) Str::uuid(),
        );

        $orderItem = $order->items()->firstOrFail();

        $recipientA = OrderRecipient::query()
            ->where('order_id', $order->id)
            ->where('supplier_id', $supplierA->id)
            ->with('items')
            ->firstOrFail();

        $recipientB = OrderRecipient::query()
            ->where('order_id', $order->id)
            ->where('supplier_id', $supplierB->id)
            ->with('items')
            ->firstOrFail();

        $recipientA->loadMissing('items.orderItem');
        $recipientB->loadMissing('items.orderItem');

        $responseA = app(SubmitSupplierOrderResponseAction::class)->execute(
            $supplierA,
            (string) $recipientA->id,
            [
                'items' => [
                    [
                        'order_recipient_item_id' => $recipientA->items->firstOrFail()->id,
                        'availability_status' => 'partial',
                        'available_quantity' => 80,
                        'offered_unit_price' => '90.00',
                        'response_notes' => null,
                    ],
                ],
            ],
            (string) Str::uuid(),
        );

        $responseB = app(SubmitSupplierOrderResponseAction::class)->execute(
            $supplierB,
            (string) $recipientB->id,
            [
                'items' => [
                    [
                        'order_recipient_item_id' => $recipientB->items->firstOrFail()->id,
                        'availability_status' => 'partial',
                        'available_quantity' => 20,
                        'offered_unit_price' => '95.00',
                        'response_notes' => null,
                    ],
                ],
            ],
            (string) Str::uuid(),
        );

        $responseItemA = (string) $responseA->items->firstOrFail()->id;
        $responseItemB = (string) $responseB->items->firstOrFail()->id;

        $this->actAs($buyer);

        $this
            ->getJson("/api/v1/orders/{$order->id}/supplier-responses")
            ->assertOk()
            ->assertJsonFragment(['requested_quantity' => 100])
            ->assertJsonFragment(['remaining_quantity' => 100]);

        $this
            ->putJson(
                "/api/v1/orders/{$order->id}/supplier-selection",
                [
                    'expected_version' => 1,
                    'selections' => [
                        [
                            'order_recipient_item_response_id' => $responseItemA,
                            'selected_quantity' => 80,
                        ],
                    ],
                ],
            )
            ->assertOk()
            ->assertJsonFragment(['remaining_quantity' => 20]);

        $this->assertDatabaseHas('order_item_selections', [
            'order_item_id' => $orderItem->id,
            'order_recipient_item_response_id' => $responseItemA,
            'selected_quantity' => 80,
        ]);

        $this->actAs($memberA);

        foreach ([
            'preparing',
            'ready_for_delivery',
            'out_for_delivery',
            'delivered',
        ] as $index => $status) {
            $this
                ->patchJson(
                    $this->endpoint($supplierA, $recipientA),
                    [
                        'expected_version' => 2 + $index,
                        'status' => $status,
                    ],
                )
                ->assertOk();
        }

        $recipientA->refresh();
        $this->assertSame('delivered', $recipientA->fulfillment_status->value);

        $this->actAs($buyer);

        $this
            ->putJson(
                "/api/v1/orders/{$order->id}/supplier-selection",
                [
                    'expected_version' => 2,
                    'selections' => [
                        [
                            'order_recipient_item_response_id' => $responseItemB,
                            'selected_quantity' => 20,
                        ],
                    ],
                ],
            )
            ->assertOk()
            ->assertJsonFragment(['remaining_quantity' => 0])
            ->assertJsonPath('data.aggregate_status', 'partially_completed');

        $recipientA->refresh();
        $this->assertSame('delivered', $recipientA->fulfillment_status->value);

        $this->assertDatabaseHas('order_item_selections', [
            'order_item_id' => $orderItem->id,
            'order_recipient_item_response_id' => $responseItemA,
            'selected_quantity' => 80,
        ]);

        $this->assertDatabaseHas('order_item_selections', [
            'order_item_id' => $orderItem->id,
            'order_recipient_item_response_id' => $responseItemB,
            'selected_quantity' => 20,
        ]);

        $this->actAs($memberB);

        foreach ([
            'preparing',
            'ready_for_delivery',
            'out_for_delivery',
            'delivered',
        ] as $index => $status) {
            $this
                ->patchJson(
                    $this->endpoint($supplierB, $recipientB),
                    [
                        'expected_version' => 2 + $index,
                        'status' => $status,
                    ],
                )
                ->assertOk();
        }

        $this->actAs($buyer);

        $this
            ->getJson("/api/v1/orders/{$order->id}/supplier-responses")
            ->assertOk()
            ->assertJsonPath('data.aggregate_status', 'completed')
            ->assertJsonFragment(['remaining_quantity' => 0]);

        $recipientA->refresh();
        $recipientB->refresh();
        $this->assertSame('delivered', $recipientA->fulfillment_status->value);
        $this->assertSame('delivered', $recipientB->fulfillment_status->value);
    }

    /**
     * @return array{
     *     0: User,
     *     1: User,
     *     2: Business,
     *     3: Order,
     *     4: OrderRecipient,
     *     5: string
     * }
     */
    private function fixture(): array
    {
        $buyer = User::factory()->create();
        $this->joinMarket($buyer, $this->market());
        $member = User::factory()->create();

        $supplier = $this->createSupplier(
            'Lifecycle supplier',
            $member,
        );

        $product = $this->createProduct(
            $supplier,
            (string) Str::uuid(),
            'Lifecycle product',
        );

        $order = app(OrderService::class)->create(
            $buyer,
            [
                'buyer_business_id' => $this->createBuyerBusinessFor($buyer)->id,
                'notes' => 'Full fulfillment lifecycle',
                'supplier_ids' => [$supplier->id],
                'items' => [
                    [
                        'product_id' => $product->id,
                        'quantity' => 2,
                        'expected_unit_price' => (float) $product->price,
                        'expected_supplier_id' => $supplier->id,
                    ],
                ],
            ],
            (string) Str::uuid(),
        );

        $recipient = OrderRecipient::query()
            ->where('order_id', $order->id)
            ->where('supplier_id', $supplier->id)
            ->with('items')
            ->firstOrFail();

        $responseItemId = $this->submitResponse(
            $supplier,
            $recipient,
        );

        return [
            $buyer,
            $member,
            $supplier,
            $order,
            $recipient,
            $responseItemId,
        ];
    }

    private function submitResponse(
        Business $supplier,
        OrderRecipient $recipient,
        ?string $targetProductId = null,
    ): string {
        $recipient->loadMissing('items.orderItem');

        $targetRecipientItem = $targetProductId === null
            ? $recipient->items->firstOrFail()
            : $recipient->items->first(
                static fn ($recipientItem): bool => (string) $recipientItem->orderItem->product_id
                    === $targetProductId,
            );

        if ($targetRecipientItem === null) {
            throw new \RuntimeException(
                'Target recipient item was not found.',
            );
        }

        $response = app(
            SubmitSupplierOrderResponseAction::class,
        )->execute(
            $supplier,
            (string) $recipient->id,
            [
                'items' => $recipient->items
                    ->map(
                        static fn ($recipientItem): array => [
                            'order_recipient_item_id' => $recipientItem->id,
                            'availability_status' => 'full',
                            'available_quantity' => (int) $recipientItem
                                ->orderItem
                                ->quantity,
                            'offered_unit_price' => '100.00',
                            'response_notes' => null,
                        ],
                    )
                    ->values()
                    ->all(),
            ],
            (string) Str::uuid(),
        );

        $responseItem = $response->items->firstWhere(
            'order_recipient_item_id',
            $targetRecipientItem->id,
        );

        if ($responseItem === null) {
            throw new \RuntimeException(
                'Target response item was not found.',
            );
        }

        return (string) $responseItem->id;
    }

    private function createSupplier(
        string $name,
        User $member,
    ): Business {
        $supplier = Business::query()->create([
            'name' => $name,
            'status' => 'active',
        ]);

        $supplier->categories()->attach($this->market()->id);

        $supplier->capabilities()->attach(
            'supplier',
            [
                'enabled_at' => now()->subMinute(),
                'disabled_at' => null,
            ],
        );

        $supplier->memberships()->create([
            'user_id' => $member->id,
            'status' => 'active',
            'joined_at' => now()->subDay(),
            'left_at' => null,
        ]);

        return $supplier;
    }

    private function createProduct(
        Business $supplier,
        string $id,
        string $name,
    ): Product {
        $product = new Product;

        $product->id = $id;
        $product->supplier_id = $supplier->id;
        $product->name = $name;
        $product->description = null;
        $product->category = '';
        $product->brand = '';
        $product->price = 100;
        $product->quantity = 100;
        $product->is_available = true;
        $product->image_url = null;
        $product->colors = [];
        $product->discount = 0;
        $product->rating = 0;

        $product->save();

        return $product;
    }

    private function endpoint(
        Business $supplier,
        OrderRecipient $recipient,
    ): string {
        return "/api/v1/businesses/{$supplier->id}"
            ."/received-orders/{$recipient->id}"
            .'/fulfillment';
    }

    private function actAs(User $user): void
    {
        Auth::forgetGuards();

        Sanctum::actingAs($user);
    }
}
