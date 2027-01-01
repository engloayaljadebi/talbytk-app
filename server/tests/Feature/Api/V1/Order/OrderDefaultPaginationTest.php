<?php

declare(strict_types=1);

namespace Tests\Feature\Api\V1\Order;

use App\Models\Order;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Str;
use Laravel\Sanctum\Sanctum;
use Tests\Concerns\CreatesBuyerBusiness;
use Tests\TestCase;

final class OrderDefaultPaginationTest extends TestCase
{
    use CreatesBuyerBusiness;
    use RefreshDatabase;

    public function test_orders_index_defaults_to_paginated_response_without_query_params(): void
    {
        $user = User::factory()->create(['status' => 'active']);
        $buyerBusiness = $this->createBuyerBusinessFor($user);
        $sameTimestamp = now()->startOfSecond();

        for ($i = 1; $i <= 25; $i++) {
            Order::query()->create([
                'user_id' => $user->id,
                'buyer_business_id' => $buyerBusiness->id,
                'buyer_business_name' => $buyerBusiness->name,
                'idempotency_key' => (string) Str::uuid(),
                'idempotency_payload_hash' => hash('sha256', "order-{$i}"),
                'status' => 'pending',
                'created_at' => $sameTimestamp,
                'updated_at' => $sameTimestamp,
            ]);
        }

        Sanctum::actingAs($user);

        $page1 = $this->getJson('/api/v1/orders')
            ->assertOk()
            ->assertJsonCount(20, 'data')
            ->assertJsonPath('meta.current_page', 1)
            ->assertJsonPath('meta.per_page', 20)
            ->assertJsonPath('meta.last_page', 2)
            ->assertJsonPath('meta.total', 25);

        $page2 = $this->getJson('/api/v1/orders?page=2')
            ->assertOk()
            ->assertJsonCount(5, 'data')
            ->assertJsonPath('meta.current_page', 2)
            ->assertJsonPath('meta.per_page', 20)
            ->assertJsonPath('meta.last_page', 2)
            ->assertJsonPath('meta.total', 25);

        $page1Ids = array_column($page1->json('data'), 'id');
        $page2Ids = array_column($page2->json('data'), 'id');
        $this->assertCount(25, array_unique(array_merge($page1Ids, $page2Ids)));
    }

    public function test_orders_index_rejects_per_page_above_limit(): void
    {
        $user = User::factory()->create(['status' => 'active']);
        Sanctum::actingAs($user);

        $this->getJson('/api/v1/orders?per_page=101')
            ->assertStatus(422)
            ->assertJsonValidationErrors(['per_page']);
    }
}
