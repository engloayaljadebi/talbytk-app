<?php

namespace Tests\Feature\Api\V1\Order;

use App\Enums\Order\AvailabilityStatus;
use App\Http\Resources\Api\V1\OrderRecipientResource;
use App\Models\Business;
use App\Models\BusinessMembership;
use App\Models\BusinessRole;
use App\Models\OrderItemSelection;
use App\Models\OrderRecipientItemResponse;
use App\Models\OrderRecipientResponse;
use App\Models\Product;
use App\Models\User;
use App\Services\Order\SupplierOrderQueryService;
use Database\Seeders\BusinessCapabilitySeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Str;
use Tests\Support\BuildsBusinessMarkets;
use Tests\TestCase;

class OrderApiTest extends TestCase
{
    use BuildsBusinessMarkets;
    use RefreshDatabase;

    private const IDEMPOTENCY_KEY = '550e8400-e29b-41d4-a716-446655440000';

    private const PRODUCT_ID = '00000000-0000-4000-8000-000000000101';

    private const SECOND_PRODUCT_ID = '00000000-0000-4000-8000-000000000102';

    private function createBuyerBusinessFor(
        User $user,
        string $roleCode = 'owner',
        string $name = 'Buyer Business',
    ): Business {
        $business = Business::query()->create([
            'name' => $name,
            'status' => 'active',
        ]);

        $membership = BusinessMembership::query()->create([
            'user_id' => $user->id,
            'business_id' => $business->id,
            'status' => 'active',
            'joined_at' => now(),
        ]);

        $role = BusinessRole::query()->firstOrCreate(
            ['code' => $roleCode],
            ['name' => ucfirst($roleCode)],
        );

        $membership->roles()->attach($role->code);

        return $business;
    }

    public function test_phase3a_active_business_identity_is_saved_and_returned(): void
    {
        $user = User::factory()->create();
        $this->joinMarket($user, $this->market());

        $supplier = $this->createSupplier('Identity supplier');
        $payload = $this->orderPayload($supplier, $user);

        $buyer = Business::query()->findOrFail(
            $payload['buyer_business_id'],
        );

        $response = $this
            ->withToken($this->tokenFor($user))
            ->withHeader('Idempotency-Key', self::IDEMPOTENCY_KEY)
            ->postJson('/api/v1/orders', $payload)
            ->assertCreated()
            ->assertJsonPath('data.buyer_business_id', $buyer->id)
            ->assertJsonPath('data.buyer_business_name', $buyer->name);

        $this->assertDatabaseHas('orders', [
            'id' => $response->json('data.id'),
            'user_id' => $user->id,
            'buyer_business_id' => $buyer->id,
            'buyer_business_name' => $buyer->name,
        ]);

        $this->assertDatabaseCount('orders', 1);
    }

    public function test_phase3a_rejects_missing_buyer_business(): void
    {
        $user = User::factory()->create();
        $this->joinMarket($user, $this->market());

        $supplier = $this->createSupplier('Required business supplier');
        $payload = $this->orderPayload($supplier, $user);

        unset($payload['buyer_business_id']);

        $this
            ->withToken($this->tokenFor($user))
            ->withHeader('Idempotency-Key', self::IDEMPOTENCY_KEY)
            ->postJson('/api/v1/orders', $payload)
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['buyer_business_id']);

        $this->assertDatabaseCount('orders', 0);
        $this->assertDatabaseCount('order_items', 0);
        $this->assertDatabaseCount('order_recipients', 0);
    }

    public function test_phase3a_rejects_business_owned_by_another_user(): void
    {
        $user = User::factory()->create();
        $otherUser = User::factory()->create();

        $this->joinMarket($user, $this->market());

        $supplier = $this->createSupplier('Ownership supplier');
        $payload = $this->orderPayload($supplier, $otherUser);

        $this
            ->withToken($this->tokenFor($user))
            ->withHeader('Idempotency-Key', self::IDEMPOTENCY_KEY)
            ->postJson('/api/v1/orders', $payload)
            ->assertForbidden();

        $this->assertDatabaseCount('orders', 0);
        $this->assertDatabaseCount('order_items', 0);
        $this->assertDatabaseCount('order_recipients', 0);
    }

    public function test_phase3a_rejects_suspended_buyer_business(): void
    {
        $user = User::factory()->create();
        $this->joinMarket($user, $this->market());

        $supplier = $this->createSupplier('Suspension supplier');
        $payload = $this->orderPayload($supplier, $user);

        Business::query()
            ->whereKey($payload['buyer_business_id'])
            ->update(['status' => 'suspended']);

        $this
            ->withToken($this->tokenFor($user))
            ->withHeader('Idempotency-Key', self::IDEMPOTENCY_KEY)
            ->postJson('/api/v1/orders', $payload)
            ->assertForbidden();

        $this->assertDatabaseCount('orders', 0);
        $this->assertDatabaseCount('order_recipients', 0);
    }

    public function test_phase3a_rejects_closed_buyer_business(): void
    {
        $user = User::factory()->create();
        $this->joinMarket($user, $this->market());

        $supplier = $this->createSupplier('Closed business supplier');
        $payload = $this->orderPayload($supplier, $user);

        Business::query()
            ->whereKey($payload['buyer_business_id'])
            ->update(['status' => 'closed']);

        $this
            ->withToken($this->tokenFor($user))
            ->withHeader('Idempotency-Key', self::IDEMPOTENCY_KEY)
            ->postJson('/api/v1/orders', $payload)
            ->assertForbidden();

        $this->assertDatabaseCount('orders', 0);
        $this->assertDatabaseCount('order_recipients', 0);
    }

    public function test_phase3a_rejects_disabled_buyer_role(): void
    {
        $user = User::factory()->create();
        $this->joinMarket($user, $this->market());

        $supplier = $this->createSupplier('Disabled role supplier');
        $payload = $this->orderPayload($supplier, $user);

        $updated = BusinessRole::query()
            ->where('code', 'owner')
            ->update(['is_active' => false]);

        $this->assertSame(1, $updated);

        $this
            ->withToken($this->tokenFor($user))
            ->withHeader('Idempotency-Key', self::IDEMPOTENCY_KEY)
            ->postJson('/api/v1/orders', $payload)
            ->assertForbidden();

        $this->assertDatabaseCount('orders', 0);
    }

    public function test_phase3a_preserves_original_business_name_on_replay(): void
    {
        $user = User::factory()->create();
        $this->joinMarket($user, $this->market());

        $supplier = $this->createSupplier('Replay identity supplier');
        $payload = $this->orderPayload($supplier, $user);

        $buyer = Business::query()->findOrFail(
            $payload['buyer_business_id'],
        );

        $originalName = $buyer->name;

        $first = $this
            ->withToken($this->tokenFor($user))
            ->withHeader('Idempotency-Key', self::IDEMPOTENCY_KEY)
            ->postJson('/api/v1/orders', $payload)
            ->assertCreated();

        $buyer->update(['name' => 'Renamed buyer business']);

        $this->assertSame(
            'Renamed buyer business',
            $buyer->refresh()->name,
        );

        $second = $this
            ->withToken($this->tokenFor($user))
            ->withHeader('Idempotency-Key', self::IDEMPOTENCY_KEY)
            ->postJson('/api/v1/orders', $payload)
            ->assertCreated();

        $this->assertSame(
            $first->json('data.id'),
            $second->json('data.id'),
        );

        $this->assertSame(
            $first->json('data.order_number'),
            $second->json('data.order_number'),
        );

        $this->assertSame(
            $originalName,
            $second->json('data.buyer_business_name'),
        );

        $this->assertDatabaseHas('orders', [
            'id' => $first->json('data.id'),
            'buyer_business_id' => $buyer->id,
            'buyer_business_name' => $originalName,
        ]);

        $this->assertDatabaseCount('orders', 1);
        $this->assertDatabaseCount('order_recipients', 1);
    }

    public function test_phase3a_supplier_query_loads_official_buyer_identity(): void
    {
        $user = User::factory()->create();
        $this->joinMarket($user, $this->market());

        $supplier = $this->createSupplier('Recipient identity supplier');
        $payload = $this->orderPayload($supplier, $user);

        $buyer = Business::query()->findOrFail(
            $payload['buyer_business_id'],
        );

        $created = $this
            ->withToken($this->tokenFor($user))
            ->withHeader('Idempotency-Key', self::IDEMPOTENCY_KEY)
            ->postJson('/api/v1/orders', $payload)
            ->assertCreated();

        $query = app(
            SupplierOrderQueryService::class,
        );

        $recipients = $query->receivedOrders($supplier);

        $this->assertCount(1, $recipients);

        $recipient = $recipients->first();

        $this->assertTrue($recipient->relationLoaded('order'));

        $this->assertSame(
            $created->json('data.id'),
            $recipient->order->id,
        );

        $this->assertSame(
            $buyer->id,
            $recipient->order->buyer_business_id,
        );

        $this->assertSame(
            $buyer->name,
            $recipient->order->buyer_business_name,
        );

        $resource = new OrderRecipientResource(
            $recipient,
        );

        $data = $resource->resolve(request());

        $this->assertSame($buyer->id, $data['buyer_business_id']);
        $this->assertSame($buyer->name, $data['buyer_business_name']);
        $this->assertSame($supplier->name, $data['supplier_name']);

        $this->assertSame(
            $created->json('data.order_number'),
            $data['order_number'],
        );

        foreach ([
            'user_id',
            'buyer_user_id',
            'buyer_email',
            'buyer_phone',
            'buyer_personal_name',
            'employee_name',
        ] as $privateField) {
            $this->assertArrayNotHasKey($privateField, $data);
        }

        $this->assertArrayHasKey('buyer_business_governorate', $data);
        $this->assertNull($data['buyer_business_governorate']);

        $buyer->locations()->create([
            'name' => 'Secondary Branch',
            'type' => 'branch',
            'timezone' => 'Asia/Aden',
            'country_code' => 'YE',
            'administrative_area' => 'عدن',
            'is_primary' => false,
            'status' => 'active',
        ]);

        $recipientsWithSecondary = $query->receivedOrders($supplier);
        $dataWithSecondary = (new OrderRecipientResource(
            $recipientsWithSecondary->first(),
        ))->resolve(request());

        $this->assertArrayHasKey('buyer_business_governorate', $dataWithSecondary);
        $this->assertNull($dataWithSecondary['buyer_business_governorate']);

        $buyer->locations()->create([
            'name' => 'Main Branch',
            'type' => 'branch',
            'timezone' => 'Asia/Aden',
            'country_code' => 'YE',
            'administrative_area' => 'صنعاء',
            'is_primary' => true,
            'status' => 'active',
        ]);

        $recipientsWithPrimary = $query->receivedOrders($supplier);
        $dataWithPrimary = (new OrderRecipientResource(
            $recipientsWithPrimary->first(),
        ))->resolve(request());

        $this->assertSame('صنعاء', $dataWithPrimary['buyer_business_governorate']);
    }

    public function test_phase3a_received_order_detail_shows_district_and_blocks_other_suppliers(): void
    {
        $buyerUser = User::factory()->create();
        $this->joinMarket($buyerUser, $this->market());

        $supplierUser = User::factory()->create();
        $this->joinMarket($supplierUser, $this->market());
        $supplier = $this->createSupplier('Detail supplier');
        $ownerRole = BusinessRole::query()->firstOrCreate(
            ['code' => 'owner'],
            ['name' => 'Owner'],
        );
        $supplierMembership = BusinessMembership::query()->create([
            'user_id' => $supplierUser->id,
            'business_id' => $supplier->id,
            'status' => 'active',
            'joined_at' => now(),
        ]);
        $supplierMembership->roles()->attach($ownerRole->code);

        $otherSupplierUser = User::factory()->create();
        $this->joinMarket($otherSupplierUser, $this->market());
        $otherSupplier = $this->createSupplier('Other supplier');
        $otherMembership = BusinessMembership::query()->create([
            'user_id' => $otherSupplierUser->id,
            'business_id' => $otherSupplier->id,
            'status' => 'active',
            'joined_at' => now(),
        ]);
        $otherMembership->roles()->attach($ownerRole->code);

        $payload = $this->orderPayload($supplier, $buyerUser);
        $buyer = Business::query()->findOrFail($payload['buyer_business_id']);

        $buyer->locations()->create([
            'name' => 'Closed Main',
            'type' => 'branch',
            'timezone' => 'Asia/Aden',
            'country_code' => 'YE',
            'administrative_area' => 'تعز',
            'district' => 'المظفر',
            'is_primary' => false,
            'status' => 'closed',
        ]);

        $buyer->locations()->create([
            'name' => 'Active Main',
            'type' => 'branch',
            'timezone' => 'Asia/Aden',
            'country_code' => 'YE',
            'administrative_area' => 'صنعاء',
            'district' => 'السبعين',
            'is_primary' => true,
            'status' => 'active',
        ]);

        $created = $this
            ->withToken($this->tokenFor($buyerUser))
            ->withHeader('Idempotency-Key', self::IDEMPOTENCY_KEY)
            ->postJson('/api/v1/orders', $payload)
            ->assertCreated();

        $listResponse = $this
            ->actingAs($supplierUser)
            ->getJson("/api/v1/businesses/{$supplier->id}/received-orders")
            ->assertOk();

        $listItem = $listResponse->json('data.0');
        $recipientId = $listItem['id'];
        $this->assertSame('صنعاء', $listItem['buyer_business_governorate']);
        $this->assertArrayNotHasKey('buyer_business_district', $listItem);

        $detailResponse = $this
            ->actingAs($supplierUser)
            ->getJson("/api/v1/businesses/{$supplier->id}/received-orders/{$recipientId}")
            ->assertOk();

        $this->assertSame('صنعاء', $detailResponse->json('data.buyer_business_governorate'));
        $this->assertSame('السبعين', $detailResponse->json('data.buyer_business_district'));

        $this
            ->actingAs($otherSupplierUser)
            ->getJson("/api/v1/businesses/{$otherSupplier->id}/received-orders/{$recipientId}")
            ->assertNotFound();
    }

    public function test_phase3a_protected_address_and_phone_require_active_selection(): void
    {
        $buyerUser = User::factory()->create();
        $this->joinMarket($buyerUser, $this->market());

        $supplierUser = User::factory()->create();
        $this->joinMarket($supplierUser, $this->market());
        $supplier = $this->createSupplier('Selected supplier');
        $ownerRole = BusinessRole::query()->firstOrCreate(
            ['code' => 'owner'],
            ['name' => 'Owner'],
        );
        $membership = BusinessMembership::query()->create([
            'user_id' => $supplierUser->id,
            'business_id' => $supplier->id,
            'status' => 'active',
            'joined_at' => now(),
        ]);
        $membership->roles()->attach($ownerRole->code);

        $payload = $this->orderPayload($supplier, $buyerUser);
        $buyer = Business::query()->findOrFail($payload['buyer_business_id']);

        $buyer->locations()->create([
            'name' => 'Main Store',
            'type' => 'store',
            'timezone' => 'Asia/Aden',
            'country_code' => 'YE',
            'administrative_area' => 'صنعاء',
            'district' => 'الوحدة',
            'street_address' => 'شارع الزبيري - أمام البنك',
            'is_primary' => true,
            'status' => 'active',
        ]);

        $buyer->contacts()->create([
            'type' => 'email',
            'value' => 'private@example.com',
            'is_primary' => true,
        ]);
        $buyer->contacts()->create([
            'type' => 'phone',
            'value' => '770000111',
            'is_primary' => false,
        ]);
        $buyer->contacts()->create([
            'type' => 'phone',
            'value' => '777123456',
            'is_primary' => true,
        ]);

        $created = $this
            ->withToken($this->tokenFor($buyerUser))
            ->withHeader('Idempotency-Key', self::IDEMPOTENCY_KEY)
            ->postJson('/api/v1/orders', $payload)
            ->assertCreated();

        $listResponse = $this
            ->actingAs($supplierUser)
            ->getJson("/api/v1/businesses/{$supplier->id}/received-orders")
            ->assertOk();

        $recipientId = $listResponse->json('data.0.id');
        $orderRecipientItemId = $listResponse->json('data.0.items.0.id');

        $beforeSelection = $this
            ->actingAs($supplierUser)
            ->getJson("/api/v1/businesses/{$supplier->id}/received-orders/{$recipientId}")
            ->assertOk();

        $this->assertArrayNotHasKey('buyer_business_street_address', $beforeSelection->json('data'));
        $this->assertArrayNotHasKey('buyer_business_contact_phone', $beforeSelection->json('data'));

        $response = OrderRecipientResponse::query()->create([
            'order_recipient_id' => $recipientId,
            'idempotency_key' => (string) Str::uuid(),
            'idempotency_payload_hash' => hash('sha256', 'test'),
        ]);

        $responseItem = OrderRecipientItemResponse::query()->create([
            'order_recipient_response_id' => $response->id,
            'order_recipient_item_id' => $orderRecipientItemId,
            'requested_quantity' => 5,
            'available_quantity' => 5,
            'availability_status' => AvailabilityStatus::Full->value,
            'unit_price' => 100,
        ]);

        $selection = OrderItemSelection::query()->create([
            'order_item_id' => $created->json('data.items.0.id'),
            'order_recipient_item_response_id' => $responseItem->id,
            'selected_quantity' => 5,
        ]);

        $afterSelection = $this
            ->actingAs($supplierUser)
            ->getJson("/api/v1/businesses/{$supplier->id}/received-orders/{$recipientId}")
            ->assertOk();

        $this->assertSame('شارع الزبيري - أمام البنك', $afterSelection->json('data.buyer_business_street_address'));
        $this->assertSame('777123456', $afterSelection->json('data.buyer_business_contact_phone'));

        $listAfterSelection = $this
            ->actingAs($supplierUser)
            ->getJson("/api/v1/businesses/{$supplier->id}/received-orders")
            ->assertOk();

        $this->assertArrayNotHasKey('buyer_business_street_address', $listAfterSelection->json('data.0'));
        $this->assertArrayNotHasKey('buyer_business_contact_phone', $listAfterSelection->json('data.0'));

        $selection->delete();

        $afterCancel = $this
            ->actingAs($supplierUser)
            ->getJson("/api/v1/businesses/{$supplier->id}/received-orders/{$recipientId}")
            ->assertOk();

        $this->assertArrayNotHasKey('buyer_business_street_address', $afterCancel->json('data'));
        $this->assertArrayNotHasKey('buyer_business_contact_phone', $afterCancel->json('data'));
    }

    public function test_phase3a_rejects_reusing_key_with_different_business(): void
    {
        $user = User::factory()->create();
        $this->joinMarket($user, $this->market());

        $supplier = $this->createSupplier('Business conflict supplier');
        $payload = $this->orderPayload($supplier, $user);

        $this
            ->withToken($this->tokenFor($user))
            ->withHeader('Idempotency-Key', self::IDEMPOTENCY_KEY)
            ->postJson('/api/v1/orders', $payload)
            ->assertCreated();

        $otherBusiness = $this->createBuyerBusinessFor(
            $user,
            'owner',
            'Second buyer business',
        );

        $payload['buyer_business_id'] = $otherBusiness->id;

        $this
            ->withToken($this->tokenFor($user))
            ->withHeader('Idempotency-Key', self::IDEMPOTENCY_KEY)
            ->postJson('/api/v1/orders', $payload)
            ->assertConflict();

        $this->assertDatabaseCount('orders', 1);
        $this->assertDatabaseCount('order_recipients', 1);
    }

    public function test_unauthenticated_user_cannot_create_order(): void
    {
        $this
            ->postJson('/api/v1/orders', [])
            ->assertUnauthorized();

        $this->assertDatabaseCount('orders', 0);
        $this->assertDatabaseCount('order_items', 0);
    }

    public function test_inactive_user_cannot_create_order(): void
    {
        $user = User::factory()->create([
            'status' => 'active',
        ]);

        $token = $this->tokenFor($user);

        $user->update([
            'status' => 'suspended',
        ]);

        $this
            ->withToken($token)
            ->postJson('/api/v1/orders', [])
            ->assertForbidden()
            ->assertJsonPath(
                'code',
                'ACCOUNT_INACTIVE',
            );

        $this->assertDatabaseCount('orders', 0);
        $this->assertDatabaseCount('order_items', 0);
    }

    public function test_items_are_required(): void
    {
        $user = User::factory()->create();
        $this->joinMarket($user, $this->market());

        $this
            ->withToken($this->tokenFor($user))
            ->withHeader(
                'Idempotency-Key',
                self::IDEMPOTENCY_KEY,
            )
            ->postJson('/api/v1/orders', [
                'notes' => 'Test order',
                'supplier_ids' => ['00000000-0000-4000-8000-000000000001'],
            ])
            ->assertUnprocessable()
            ->assertJsonValidationErrors([
                'items',
            ]);

        $this->assertDatabaseCount('orders', 0);
    }

    public function test_item_quantity_must_be_greater_than_zero(): void
    {
        $user = User::factory()->create();
        $this->joinMarket($user, $this->market());
        $supplier = $this->createSupplier('Quantity supplier');

        $payload = $this->orderPayload($supplier, $user);
        $payload['items'][0]['quantity'] = 0;

        $this
            ->withToken($this->tokenFor($user))
            ->withHeader(
                'Idempotency-Key',
                self::IDEMPOTENCY_KEY,
            )
            ->postJson('/api/v1/orders', $payload)
            ->assertUnprocessable()
            ->assertJsonValidationErrors([
                'items.0.quantity',
            ]);

        $this->assertDatabaseCount('orders', 0);
    }

    public function test_expected_supplier_id_must_be_valid_uuid(): void
    {
        $user = User::factory()->create();
        $this->joinMarket($user, $this->market());
        $supplier = $this->createSupplier('Expected supplier');

        $payload = $this->orderPayload($supplier, $user);
        $payload['items'][0]['expected_supplier_id'] = 'not-a-uuid';

        $this
            ->withToken($this->tokenFor($user))
            ->withHeader(
                'Idempotency-Key',
                self::IDEMPOTENCY_KEY,
            )
            ->postJson('/api/v1/orders', $payload)
            ->assertUnprocessable()
            ->assertJsonValidationErrors([
                'items.0.expected_supplier_id',
            ]);

        $this->assertDatabaseCount('orders', 0);
        $this->assertDatabaseCount('order_items', 0);
    }

    public function test_supplier_must_have_active_supplier_capability(): void
    {
        $user = User::factory()->create();
        $this->joinMarket($user, $this->market());

        $supplier = $this->createSupplier(
            name: 'Disabled supplier',
            active: false,
        );

        $this
            ->withToken($this->tokenFor($user))
            ->withHeader(
                'Idempotency-Key',
                self::IDEMPOTENCY_KEY,
            )
            ->postJson(
                '/api/v1/orders',
                $this->orderPayload($supplier, $user),
            )
            ->assertUnprocessable()
            ->assertJsonValidationErrors([
                'items.0.product_id',
            ]);

        // Commercial validation must not leave a partial aggregate.
        $this->assertDatabaseCount('orders', 0);
        $this->assertDatabaseCount('order_items', 0);
    }

    public function test_authenticated_active_user_can_create_order(): void
    {
        $user = User::factory()->create();
        $this->joinMarket($user, $this->market());

        $supplier = $this->createSupplier(
            name: 'Active supplier',
        );

        $response = $this
            ->withToken($this->tokenFor($user))
            ->withHeader(
                'Idempotency-Key',
                self::IDEMPOTENCY_KEY,
            )
            ->postJson(
                '/api/v1/orders',
                $this->orderPayload($supplier, $user),
            );

        $response
            ->assertCreated()
            ->assertJsonPath('data.status', 'pending')
            ->assertJsonPath(
                'data.aggregate_status',
                'pending_responses',
            )
            ->assertJsonPath('data.notes', 'Test order')
            ->assertJsonPath(
                'data.items.0.supplier_id',
                $supplier->id,
            );
    }

    public function test_idempotency_key_is_required(): void
    {
        $user = User::factory()->create();
        $this->joinMarket($user, $this->market());

        $supplier = $this->createSupplier(
            name: 'Idempotency supplier',
        );

        $this
            ->withToken($this->tokenFor($user))
            ->postJson(
                '/api/v1/orders',
                $this->orderPayload($supplier, $user),
            )
            ->assertUnprocessable()
            ->assertJsonValidationErrors([
                'Idempotency-Key',
            ]);

        $this->assertDatabaseCount('orders', 0);
        $this->assertDatabaseCount('order_items', 0);
    }

    public function test_idempotency_key_must_be_valid_uuid(): void
    {
        $user = User::factory()->create();
        $this->joinMarket($user, $this->market());

        $supplier = $this->createSupplier(
            name: 'Invalid key supplier',
        );

        $this
            ->withToken($this->tokenFor($user))
            ->withHeader(
                'Idempotency-Key',
                'not-a-valid-uuid',
            )
            ->postJson(
                '/api/v1/orders',
                $this->orderPayload($supplier, $user),
            )
            ->assertUnprocessable()
            ->assertJsonValidationErrors([
                'Idempotency-Key',
            ]);

        $this->assertDatabaseCount('orders', 0);
        $this->assertDatabaseCount('order_items', 0);
    }

    public function test_same_idempotency_key_and_payload_returns_same_order(): void
    {
        $user = User::factory()->create();
        $this->joinMarket($user, $this->market());

        $supplier = $this->createSupplier(
            name: 'Replay supplier',
        );

        $payload = $this->orderPayload($supplier, $user);

        $firstResponse = $this
            ->withToken($this->tokenFor($user))
            ->withHeader(
                'Idempotency-Key',
                self::IDEMPOTENCY_KEY,
            )
            ->postJson('/api/v1/orders', $payload)
            ->assertCreated();

        $secondResponse = $this
            ->withToken($this->tokenFor($user))
            ->withHeader(
                'Idempotency-Key',
                self::IDEMPOTENCY_KEY,
            )
            ->postJson('/api/v1/orders', $payload)
            ->assertCreated();

        $firstOrderId = $firstResponse->json('data.id');
        $secondOrderId = $secondResponse->json('data.id');

        $this->assertSame(
            $firstOrderId,
            $secondOrderId,
        );

        $this->assertDatabaseHas('orders', [
            'id' => $firstOrderId,
            'user_id' => $user->id,
            'idempotency_key' => self::IDEMPOTENCY_KEY,
        ]);

        // Replay must not create a duplicate aggregate.
        $this->assertDatabaseCount('orders', 1);
        $this->assertDatabaseCount('order_items', 1);
    }

    public function test_same_idempotency_key_with_different_payload_is_conflict(): void
    {
        $user = User::factory()->create();
        $this->joinMarket($user, $this->market());

        $supplier = $this->createSupplier(
            name: 'Conflict supplier',
        );

        $payload = $this->orderPayload($supplier, $user);

        $this
            ->withToken($this->tokenFor($user))
            ->withHeader(
                'Idempotency-Key',
                self::IDEMPOTENCY_KEY,
            )
            ->postJson('/api/v1/orders', $payload)
            ->assertCreated();

        $differentPayload = $payload;
        $differentPayload['notes'] = 'Different logical order';

        $this
            ->withToken($this->tokenFor($user))
            ->withHeader(
                'Idempotency-Key',
                self::IDEMPOTENCY_KEY,
            )
            ->postJson(
                '/api/v1/orders',
                $differentPayload,
            )
            ->assertStatus(409);

        // Conflict must not mutate the original aggregate.
        $this->assertDatabaseCount('orders', 1);
        $this->assertDatabaseCount('order_items', 1);

        $this->assertDatabaseHas('orders', [
            'user_id' => $user->id,
            'idempotency_key' => self::IDEMPOTENCY_KEY,
            'notes' => 'Test order',
        ]);
    }

    public function test_same_idempotency_key_is_scoped_per_user(): void
    {
        $firstUser = User::factory()->create();
        $this->joinMarket($firstUser, $this->market());
        $secondUser = User::factory()->create();
        $this->joinMarket($secondUser, $this->market());

        $supplier = $this->createSupplier(
            name: 'Shared key supplier',
        );

        $payload = $this->orderPayload($supplier, $firstUser);

        $firstResponse = $this
            ->withToken($this->tokenFor($firstUser))
            ->withHeader(
                'Idempotency-Key',
                self::IDEMPOTENCY_KEY,
            )
            ->postJson('/api/v1/orders', $payload)
            ->assertCreated();

        /*
         * Feature tests reuse the application instance.
         * Reset the resolved guard before authenticating another user.
         */
        Auth::forgetGuards();

        $secondPayload = $payload;
        $secondPayload['buyer_business_id'] = $this->createBuyerBusinessFor($secondUser)->id;

        $secondResponse = $this
            ->withToken($this->tokenFor($secondUser))
            ->withHeader(
                'Idempotency-Key',
                self::IDEMPOTENCY_KEY,
            )
            ->postJson('/api/v1/orders', $secondPayload)
            ->assertCreated();

        $this->assertNotSame(
            $firstResponse->json('data.id'),
            $secondResponse->json('data.id'),
        );

        $this->assertDatabaseHas('orders', [
            'user_id' => $firstUser->id,
            'idempotency_key' => self::IDEMPOTENCY_KEY,
        ]);

        $this->assertDatabaseHas('orders', [
            'user_id' => $secondUser->id,
            'idempotency_key' => self::IDEMPOTENCY_KEY,
        ]);

        $this->assertDatabaseCount('orders', 2);
        $this->assertDatabaseCount('order_items', 2);
    }

    public function test_order_and_order_items_are_persisted(): void
    {
        $user = User::factory()->create();
        $this->joinMarket($user, $this->market());

        $supplier = $this->createSupplier(
            name: 'Persistence supplier',
        );

        $response = $this
            ->withToken($this->tokenFor($user))
            ->withHeader(
                'Idempotency-Key',
                self::IDEMPOTENCY_KEY,
            )
            ->postJson(
                '/api/v1/orders',
                $this->orderPayload($supplier, $user),
            )
            ->assertCreated();

        $orderId = $response->json('data.id');

        // نجاح HTTP وحده غير كافٍ؛ نثبت أن الـ Aggregate
        // تم حفظه فعليًا في orders و order_items.
        $this->assertDatabaseHas('orders', [
            'id' => $orderId,
            'user_id' => $user->id,
            'status' => 'pending',
            'notes' => 'Test order',
        ]);

        $this->assertDatabaseHas('order_items', [
            'order_id' => $orderId,
            'product_id' => self::PRODUCT_ID,
            'product_name' => 'Test product',
            'quantity' => 2,
            'supplier_id' => $supplier->id,
            'supplier_name' => $supplier->name,
        ]);

        $this->assertDatabaseCount('orders', 1);
        $this->assertDatabaseCount('order_items', 1);
    }

    public function test_multi_supplier_order_can_be_created(): void
    {
        $user = User::factory()->create();
        $this->joinMarket($user, $this->market());

        $firstSupplier = $this->createSupplier(
            name: 'First supplier',
        );

        $secondSupplier = $this->createSupplier(
            name: 'Second supplier',
        );

        $firstProduct = $this->createProduct(
            supplier: $firstSupplier,
            id: self::PRODUCT_ID,
            name: 'First product',
            price: 100,
        );

        $secondProduct = $this->createProduct(
            supplier: $secondSupplier,
            id: self::SECOND_PRODUCT_ID,
            name: 'Second product',
            price: 250,
        );

        // One Order may contain authoritative Products from many Suppliers.
        $payload = [
            'notes' => 'Multi supplier order',
            'supplier_ids' => [
                $firstSupplier->id,
                $secondSupplier->id,
            ],
            'buyer_business_id' => $this->createBuyerBusinessFor($user)->id,
            'items' => [
                [
                    'product_id' => $firstProduct->id,
                    'quantity' => 2,
                    'expected_unit_price' => 100,
                    'expected_supplier_id' => $firstSupplier->id,
                ],
                [
                    'product_id' => $secondProduct->id,
                    'quantity' => 3,
                    'expected_unit_price' => 250,
                    'expected_supplier_id' => $secondSupplier->id,
                ],
            ],
        ];

        $response = $this
            ->withToken($this->tokenFor($user))
            ->withHeader(
                'Idempotency-Key',
                self::IDEMPOTENCY_KEY,
            )
            ->postJson('/api/v1/orders', $payload);

        $response
            ->assertCreated()
            ->assertJsonPath(
                'data.items.0.supplier_id',
                $firstSupplier->id,
            )
            ->assertJsonPath(
                'data.items.1.supplier_id',
                $secondSupplier->id,
            );

        $orderId = $response->json('data.id');

        $this->assertDatabaseCount('orders', 1);
        $this->assertDatabaseCount('order_items', 2);

        $this->assertDatabaseHas('order_items', [
            'order_id' => $orderId,
            'product_id' => $firstProduct->id,
            'supplier_id' => $firstSupplier->id,
        ]);

        $this->assertDatabaseHas('order_items', [
            'order_id' => $orderId,
            'product_id' => $secondProduct->id,
            'supplier_id' => $secondSupplier->id,
        ]);
    }

    public function test_response_contains_correct_order_structure(): void
    {
        $user = User::factory()->create();
        $this->joinMarket($user, $this->market());

        $supplier = $this->createSupplier(
            name: 'Response supplier',
        );

        $response = $this
            ->withToken($this->tokenFor($user))
            ->withHeader(
                'Idempotency-Key',
                self::IDEMPOTENCY_KEY,
            )
            ->postJson(
                '/api/v1/orders',
                $this->orderPayload($supplier, $user),
            );

        $response
            ->assertCreated()
            ->assertJsonStructure([
                'data' => [
                    'id',
                    'status',
                    'aggregate_status',
                    'notes',
                    'items' => [
                        '*' => [
                            'id',
                            'product_id',
                            'product_name',
                            'unit_price',
                            'quantity',
                            'supplier_id',
                            'supplier_name',
                            'image_url',
                        ],
                    ],
                    'created_at',
                    'updated_at',
                ],
            ])
            ->assertJsonPath('data.status', 'pending')
            ->assertJsonPath(
                'data.aggregate_status',
                'pending_responses',
            )
            ->assertJsonPath('data.notes', 'Test order')
            ->assertJsonPath(
                'data.items.0.product_id',
                self::PRODUCT_ID,
            )
            ->assertJsonPath(
                'data.items.0.product_name',
                'Test product',
            )
            ->assertJsonPath(
                'data.items.0.quantity',
                2,
            )
            ->assertJsonPath(
                'data.items.0.supplier_id',
                $supplier->id,
            )
            ->assertJsonPath(
                'data.items.0.supplier_name',
                $supplier->name,
            )
            // عقد OrderItem لا يكشف تفاصيل الربط الداخلي أو timestamps.
            ->assertJsonMissingPath('data.items.0.order_id')
            ->assertJsonMissingPath('data.items.0.created_at')
            ->assertJsonMissingPath('data.items.0.updated_at')
            ->assertJsonPath('data.items.0.unit_price', '100.00');
    }

    /**
     * Create a Sanctum token using the same authentication
     * flow used by the real API middleware.
     */
    public function test_order_number_is_server_generated_and_stable_across_retries(): void
    {
        $user = User::factory()->create();

        $this->joinMarket($user, $this->market());

        $supplier = $this->createSupplier(
            name: 'Order reference supplier',
        );

        $payload = $this->orderPayload($supplier, $user);

        $payload['order_number'] = 'TK-999999999999';

        $token = $this->tokenFor($user);

        $firstResponse = $this
            ->withToken($token)
            ->withHeader('Idempotency-Key', self::IDEMPOTENCY_KEY)
            ->postJson('/api/v1/orders', $payload)
            ->assertCreated()
            ->assertJsonPath('data.notes', 'Test order')
            ->assertJsonCount(1, 'data.items');

        $orderId = $firstResponse->json('data.id');
        $orderNumber = $firstResponse->json('data.order_number');

        $this->assertIsString($orderId);
        $this->assertIsString($orderNumber);

        $this->assertMatchesRegularExpression(
            '/^TK-[0-9]{12}$/D',
            $orderNumber,
        );

        $this->assertNotSame('TK-000000000000', $orderNumber);
        $this->assertNotSame($payload['order_number'], $orderNumber);

        $this->assertDatabaseHas('orders', [
            'id' => $orderId,
            'user_id' => $user->id,
            'order_number' => $orderNumber,
            'idempotency_key' => self::IDEMPOTENCY_KEY,
        ]);

        unset($payload['order_number']);

        $this
            ->withToken($token)
            ->withHeader('Idempotency-Key', self::IDEMPOTENCY_KEY)
            ->postJson('/api/v1/orders', $payload)
            ->assertCreated()
            ->assertJsonPath('data.id', $orderId)
            ->assertJsonPath('data.order_number', $orderNumber);

        $this->assertDatabaseCount('orders', 1);
        $this->assertDatabaseCount('order_items', 1);

        $changedPayload = $payload;
        $changedPayload['notes'] = 'Different order notes';

        $this
            ->withToken($token)
            ->withHeader('Idempotency-Key', self::IDEMPOTENCY_KEY)
            ->postJson('/api/v1/orders', $changedPayload)
            ->assertStatus(409);

        $this->assertDatabaseCount('orders', 1);

        $this
            ->withToken($token)
            ->getJson('/api/v1/orders')
            ->assertOk()
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.id', $orderId)
            ->assertJsonPath('data.0.order_number', $orderNumber);

        $this->assertDatabaseHas('orders', [
            'id' => $orderId,
            'order_number' => $orderNumber,
            'notes' => 'Test order',
        ]);
    }

    private function tokenFor(User $user): string
    {
        return $user
            ->createToken('test-device')
            ->plainTextToken;
    }

    /**
     * Create a Business with supplier capability.
     *
     * disabled_at = null means the capability is active.
     * A timestamp means the supplier capability is disabled.
     */
    private function createSupplier(
        string $name,
        bool $active = true,
    ): Business {
        // Seeder هو المصدر المرجعي لتعريف supplier و shop.
        $this->seed(BusinessCapabilitySeeder::class);

        $supplier = Business::query()->create([
            'name' => $name,
            'status' => 'active',
        ]);

        $supplier->categories()->attach($this->market()->id);

        $enabledAt = now()->subMinute();

        $supplier->capabilities()->attach('supplier', [
            'enabled_at' => $enabledAt,
            'disabled_at' => $active
                ? null
                : now(),
        ]);

        return $supplier;
    }

    /**
     * Create a server-authoritative Product fixture.
     */
    private function createProduct(
        Business $supplier,
        string $id = self::PRODUCT_ID,
        string $name = 'Test product',
        float $price = 100,
    ): Product {
        $product = new Product;

        $product->id = $id;
        $product->supplier_id = $supplier->id;
        $product->name = $name;
        $product->description = null;
        $product->category = '';
        $product->brand = '';
        $product->price = $price;
        $product->quantity = 100;
        $product->is_available = true;
        $product->image_url = null;
        $product->colors = [];
        $product->discount = 0;
        $product->rating = 0;

        $product->save();

        return $product;
    }

    /**
     * Build valid create-order intent plus commercial expectations.
     *
     * Laravel resolves the historical name/price/supplier snapshot from
     * Product instead of trusting duplicated client snapshot fields.
     *
     * @return array<string, mixed>
     */
    private function orderPayload(Business $supplier, ?User $buyer = null): array
    {
        $product = $this->createProduct($supplier);
        $buyerUser = $buyer ?? User::query()->latest('created_at')->first();
        $buyerBusinessId = $buyerUser !== null
            ? $this->createBuyerBusinessFor($buyerUser)->id
            : null;

        return [
            'buyer_business_id' => $buyerBusinessId,
            'notes' => 'Test order',
            'supplier_ids' => [$supplier->id],
            'items' => [
                [
                    'product_id' => $product->id,
                    'quantity' => 2,
                    'expected_unit_price' => (float) $product->price,
                    'expected_supplier_id' => $supplier->id,
                ],
            ],
        ];
    }
}
