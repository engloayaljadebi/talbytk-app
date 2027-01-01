<?php

declare(strict_types=1);

namespace Tests\Feature\Api\V1\Order;

use App\Models\Business;
use App\Models\Order;
use App\Models\Product;
use App\Models\User;
use App\Services\Order\OrderService;
use Database\Seeders\BusinessCapabilitySeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Str;
use Symfony\Component\HttpKernel\Exception\ConflictHttpException;
use Tests\Concerns\CreatesBuyerBusiness;
use Tests\Support\BuildsBusinessMarkets;
use Tests\TestCase;

final class OrderIdempotencyNormalizationTest extends TestCase
{
    use BuildsBusinessMarkets;
    use CreatesBuyerBusiness;
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        $this->seed(BusinessCapabilitySeeder::class);
    }

    private function seedOrderFixtures(): array
    {
        $market = $this->market();
        $buyer = User::factory()->create(['status' => 'active']);
        $buyerBusiness = $this->createBuyerBusinessFor($buyer);
        $buyerBusiness->categories()->attach($market->id);

        $supplier = Business::query()->create(['name' => 'Idempotency Supplier', 'status' => 'active']);
        $supplier->categories()->attach($market->id);
        $supplier->capabilities()->attach('supplier', ['enabled_at' => now()->subMinute(), 'disabled_at' => null]);

        $productA = new Product;
        $productA->id = '00000000-0000-4000-8000-000000000901';
        $productA->supplier_id = $supplier->id;
        $productA->name = 'Product A';
        $productA->category = '';
        $productA->brand = '';
        $productA->price = 10.00;
        $productA->quantity = 100;
        $productA->is_available = true;
        $productA->colors = [];
        $productA->discount = 0;
        $productA->rating = 0;
        $productA->save();

        $productB = new Product;
        $productB->id = '00000000-0000-4000-8000-000000000902';
        $productB->supplier_id = $supplier->id;
        $productB->name = 'Product B';
        $productB->category = '';
        $productB->brand = '';
        $productB->price = 25.50;
        $productB->quantity = 100;
        $productB->is_available = true;
        $productB->colors = [];
        $productB->discount = 0;
        $productB->rating = 0;
        $productB->save();

        return compact('buyer', 'buyerBusiness', 'supplier', 'productA', 'productB');
    }

    private function legacyHash(array $data): string
    {
        $data['supplier_ids'] = collect($data['supplier_ids'])
            ->map(static fn (mixed $id): string => trim((string) $id))
            ->unique()
            ->sort()
            ->values()
            ->all();

        $normalize = function (mixed $value) use (&$normalize): mixed {
            if (! is_array($value)) {
                return $value;
            }
            if (array_is_list($value)) {
                return array_map($normalize, $value);
            }
            ksort($value);
            foreach ($value as $k => $v) {
                $value[$k] = $normalize($v);
            }

            return $value;
        };

        return hash('sha256', json_encode($normalize($data), JSON_THROW_ON_ERROR | JSON_PRESERVE_ZERO_FRACTION));
    }

    public function test_reordered_items_uppercase_uuids_and_numeric_formats_replay_same_order(): void
    {
        $f = $this->seedOrderFixtures();
        $key = (string) Str::uuid();
        $service = app(OrderService::class);

        $originalPayload = [
            'buyer_business_id' => $f['buyerBusiness']->id,
            'notes' => 'Order note',
            'supplier_ids' => [$f['supplier']->id],
            'items' => [
                [
                    'product_id' => $f['productA']->id,
                    'quantity' => 2,
                    'expected_unit_price' => 10,
                    'expected_supplier_id' => $f['supplier']->id,
                ],
                [
                    'product_id' => $f['productB']->id,
                    'quantity' => 3,
                    'expected_unit_price' => 25.5,
                    'expected_supplier_id' => $f['supplier']->id,
                ],
            ],
        ];

        $created = $service->create($f['buyer'], $originalPayload, $key);

        $replayedPayload = [
            'buyer_business_id' => strtoupper($f['buyerBusiness']->id),
            'notes' => 'Order note',
            'supplier_ids' => [strtoupper($f['supplier']->id)],
            'items' => [
                [
                    'expected_supplier_id' => strtoupper($f['supplier']->id),
                    'expected_unit_price' => '25.50',
                    'quantity' => 3,
                    'product_id' => strtoupper($f['productB']->id),
                ],
                [
                    'expected_supplier_id' => strtoupper($f['supplier']->id),
                    'expected_unit_price' => 10.0,
                    'quantity' => 2,
                    'product_id' => strtoupper($f['productA']->id),
                ],
            ],
        ];

        $replayed = $service->create($f['buyer'], $replayedPayload, $key);

        $this->assertSame($created->id, $replayed->id);
        $this->assertDatabaseCount('orders', 1);
    }

    public function test_real_payload_change_still_throws_conflict(): void
    {
        $f = $this->seedOrderFixtures();
        $key = (string) Str::uuid();
        $service = app(OrderService::class);

        $payload = [
            'buyer_business_id' => $f['buyerBusiness']->id,
            'notes' => 'Original note',
            'supplier_ids' => [$f['supplier']->id],
            'items' => [
                [
                    'product_id' => $f['productA']->id,
                    'quantity' => 2,
                    'expected_unit_price' => 10.00,
                    'expected_supplier_id' => $f['supplier']->id,
                ],
            ],
        ];

        $service->create($f['buyer'], $payload, $key);

        $mutated = $payload;
        $mutated['items'][0]['quantity'] = 5;

        $this->expectException(ConflictHttpException::class);
        $service->create($f['buyer'], $mutated, $key);
    }

    public function test_legacy_stored_payload_hash_is_still_accepted_on_exact_replay_and_rejected_when_mutated(): void
    {
        $f = $this->seedOrderFixtures();
        $key = (string) Str::uuid();
        $payload = [
            'buyer_business_id' => $f['buyerBusiness']->id,
            'notes' => 'Legacy order',
            'supplier_ids' => [$f['supplier']->id],
            'items' => [
                [
                    'product_id' => $f['productA']->id,
                    'quantity' => 2,
                    'expected_unit_price' => 10,
                    'expected_supplier_id' => $f['supplier']->id,
                ],
            ],
        ];

        $legacyOrder = Order::query()->create([
            'user_id' => $f['buyer']->id,
            'buyer_business_id' => $f['buyerBusiness']->id,
            'buyer_business_name' => $f['buyerBusiness']->name,
            'idempotency_key' => $key,
            'idempotency_payload_hash' => $this->legacyHash($payload),
            'status' => 'pending',
            'notes' => 'Legacy order',
        ]);

        $replayed = app(OrderService::class)->create($f['buyer'], $payload, $key);
        $this->assertSame($legacyOrder->id, $replayed->id);

        $mutated = $payload;
        $mutated['notes'] = 'Tampered legacy order';

        $this->expectException(ConflictHttpException::class);
        app(OrderService::class)->create($f['buyer'], $mutated, $key);
    }
}
