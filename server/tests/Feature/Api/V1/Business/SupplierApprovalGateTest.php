<?php

namespace Tests\Feature\Api\V1\Business;

use App\Models\Business;
use App\Models\BusinessCategory;
use App\Models\User;
use Database\Seeders\BusinessCapabilitySeeder;
use Database\Seeders\BusinessRoleSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class SupplierApprovalGateTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        $this->seed(BusinessRoleSeeder::class);
        $this->seed(BusinessCapabilitySeeder::class);

        BusinessCategory::query()->firstOrCreate(
            ['code' => 'test_business_leaf'],
            [
                'name_ar' => 'Test activity category',
                'is_active' => true,
                'sort_order' => 0,
            ],
        );
    }

    public function test_new_business_starts_with_pending_supplier_and_shop_verifications(): void
    {
        $business = $this->createBusiness(['supplier', 'shop']);

        $this->assertDatabaseHas('verifications', [
            'business_id' => $business->id,
            'verification_type_code' => 'supplier_approval',
            'status' => 'pending',
        ]);

        $this->assertDatabaseMissing('business_capability_assignments', [
            'business_id' => $business->id,
            'capability_code' => 'supplier',
            'disabled_at' => null,
        ]);

        $this->assertDatabaseHas('verifications', [
            'business_id' => $business->id,
            'verification_type_code' => 'shop_approval',
            'status' => 'pending',
        ]);

        $this->assertDatabaseMissing('business_capability_assignments', [
            'business_id' => $business->id,
            'capability_code' => 'shop',
            'disabled_at' => null,
        ]);
    }

    public function test_pending_supplier_is_blocked_until_manually_approved(): void
    {
        $business = $this->createBusiness(['supplier']);

        // Unapproved supplier is hidden from discovery and blocked from supplier endpoints.
        $this->getJson('/api/v1/suppliers')
            ->assertOk()
            ->assertJsonMissing(['id' => $business->id]);

        $this->getJson('/api/v1/businesses/'.$business->id.'/received-orders')
            ->assertForbidden();

        $this->getJson("/api/v1/businesses/{$business->id}/products")
            ->assertForbidden();

        // After manual approval capability activation, endpoints are accessible.
        $business->capabilities()->attach('supplier', [
            'enabled_by_membership_id' => null,
            'enabled_at' => now(),
            'disabled_at' => null,
        ]);

        $this->getJson('/api/v1/suppliers')
            ->assertOk()
            ->assertJsonFragment(['id' => $business->id]);

        $this->getJson('/api/v1/businesses/'.$business->id.'/received-orders')
            ->assertOk();

        $this->getJson("/api/v1/businesses/{$business->id}/products")
            ->assertOk();
    }

    public function test_disabled_supplier_capability_still_blocks_supplier_endpoints(): void
    {
        $business = $this->createBusiness(['supplier']);

        $business->capabilities()->attach('supplier', [
            'enabled_by_membership_id' => null,
            'enabled_at' => now()->subMinute(),
            'disabled_at' => now(),
        ]);

        $this->getJson('/api/v1/suppliers')
            ->assertOk()
            ->assertJsonMissing(['id' => $business->id]);

        $this->getJson('/api/v1/businesses/'.$business->id.'/received-orders')
            ->assertForbidden();

        $this->getJson("/api/v1/businesses/{$business->id}/products")
            ->assertForbidden();
    }

    public function test_shop_only_registration_creates_pending_supplier_and_shop_verifications(): void
    {
        $business = $this->createBusiness(['shop']);

        $this->assertSame('active', $business->status);

        $this->assertDatabaseHas('verifications', [
            'business_id' => $business->id,
            'verification_type_code' => 'shop_approval',
            'status' => 'pending',
        ]);

        $this->assertDatabaseHas('verifications', [
            'business_id' => $business->id,
            'verification_type_code' => 'supplier_approval',
            'status' => 'pending',
        ]);

        $this->assertDatabaseMissing('business_capability_assignments', [
            'business_id' => $business->id,
            'capability_code' => 'shop',
            'disabled_at' => null,
        ]);

        $this->assertDatabaseMissing('business_capability_assignments', [
            'business_id' => $business->id,
            'capability_code' => 'supplier',
            'disabled_at' => null,
        ]);
    }

    /** @param list<string> $capabilities */
    private function createBusiness(array $capabilities): Business
    {
        Sanctum::actingAs(User::factory()->create());

        $this->postJson('/api/v1/businesses', [
            'name' => 'Supplier approval test business',
            'category_ids' => [
                BusinessCategory::query()
                    ->where('code', 'test_business_leaf')
                    ->value('id'),
            ],
            'capabilities' => $capabilities,
            'location' => [
                'name' => 'Main branch',
                'type' => 'store',
                'timezone' => 'Asia/Aden',
                'country_code' => 'YE',
            ],
            'contact' => [
                'type' => 'phone',
                'value' => '+967777123456',
            ],
        ])->assertCreated();

        return Business::query()->sole();
    }
}
