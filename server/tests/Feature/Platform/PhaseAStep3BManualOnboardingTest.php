<?php

declare(strict_types=1);

namespace Tests\Feature\Platform;

use App\Models\Business;
use App\Models\BusinessCategory;
use App\Models\PlatformRoleAssignment;
use App\Models\Product;
use App\Models\User;
use App\Models\Verification;
use App\Models\VerificationEvent;
use App\Services\Business\BusinessOnboardingService;
use App\Services\Business\SupplierApprovalReviewService;
use App\Services\Business\SupplierDiscoveryService;
use App\Services\Platform\AdminSupplierCreationService;
use App\Services\Product\ProductDiscoveryService;
use Database\Seeders\BusinessCapabilitySeeder;
use Database\Seeders\BusinessRoleSeeder;
use Database\Seeders\PlatformRbacSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

final class PhaseAStep3BManualOnboardingTest extends TestCase
{
    use RefreshDatabase;

    private BusinessCategory $leafCategory;

    protected function setUp(): void
    {
        parent::setUp();

        $this->seed([
            BusinessRoleSeeder::class,
            BusinessCapabilitySeeder::class,
            PlatformRbacSeeder::class,
        ]);

        $parent = BusinessCategory::query()->create([
            'code' => 'wholesale_root',
            'name_ar' => 'جملة',
            'is_active' => true,
            'sort_order' => 1,
        ]);

        $this->leafCategory = BusinessCategory::query()->create([
            'code' => 'food_supplies',
            'name_ar' => 'مواد غذائية',
            'parent_id' => $parent->id,
            'is_active' => true,
            'sort_order' => 1,
        ]);
    }

    public function test_onboarding_starts_pending_hidden_from_discovery_until_manually_approved(): void
    {
        $owner = User::factory()->create(['status' => 'active']);
        $buyer = User::factory()->create(['status' => 'active']);
        $admin = $this->makeAdmin();

        $onboarding = app(BusinessOnboardingService::class);

        // Give buyer an approved shop in the same category so market scope matches.
        $buyerBusiness = $this->makeApprovedBuyerBusiness($buyer);

        $business = $onboarding->create($owner, [
            'category_ids' => [$this->leafCategory->id],
            'name' => 'New Pending Supplier',
            'capabilities' => ['supplier'],
            'location' => [
                'name' => 'Main Warehouse',
                'type' => 'warehouse',
                'timezone' => 'Asia/Aden',
                'country_code' => 'YE',
                'administrative_area' => 'Sanaa',
                'locality' => 'Sanaa',
            ],
        ]);

        // Must have NO enabled capability yet.
        $this->assertDatabaseMissing('business_capability_assignments', [
            'business_id' => $business->id,
            'disabled_at' => null,
        ]);

        // Must create only the requested pending verification and its null -> pending event.
        $verification = Verification::query()
            ->where('business_id', $business->id)
            ->where('verification_type_code', 'supplier_approval')
            ->first();

        $this->assertNotNull($verification);
        $this->assertSame('pending', $verification->status);
        $this->assertNull($verification->reviewed_at);

        $event = VerificationEvent::query()
            ->where('verification_id', $verification->id)
            ->first();

        $this->assertNotNull($event);
        $this->assertNull($event->from_status);
        $this->assertSame('pending', $event->to_status);

        $this->assertDatabaseMissing('verifications', [
            'business_id' => $business->id,
            'verification_type_code' => 'shop_approval',
        ]);

        // Create a product for the pending supplier to verify product discovery exclusion too.
        $product = Product::query()->create([
            'supplier_id' => $business->id,
            'name' => 'Hidden Pending Rice',
            'category' => 'Food',
            'brand' => 'Brand',
            'price' => 50.00,
            'quantity' => 10,
            'is_available' => true,
        ]);

        // Hidden from both discovery services BEFORE manual approval.
        $suppliersBefore = app(SupplierDiscoveryService::class)->available($buyer)->pluck('id')->all();
        $productsBefore = app(ProductDiscoveryService::class)->getDiscoverableProducts($buyer)->pluck('id')->all();

        $this->assertNotContains($business->id, $suppliersBefore);
        $this->assertNotContains($product->id, $productsBefore);

        // Manually approve supplier_approval.
        $supplierVerification = Verification::query()
            ->where('business_id', $business->id)
            ->where('verification_type_code', 'supplier_approval')
            ->firstOrFail();

        app(SupplierApprovalReviewService::class)->approve(
            $supplierVerification->id,
            $admin,
            'Documents verified',
        );

        // Immediately visible in both discovery services AFTER approval.
        $suppliersAfter = app(SupplierDiscoveryService::class)->available($buyer)->pluck('id')->all();
        $productsAfter = app(ProductDiscoveryService::class)->getDiscoverableProducts($buyer)->pluck('id')->all();

        $this->assertContains($business->id, $suppliersAfter);
        $this->assertContains($product->id, $productsAfter);
        $this->assertNotNull($buyerBusiness->id);
    }

    public function test_admin_supplier_creation_starts_pending_without_enabled_capabilities(): void
    {
        $admin = $this->makeAdmin();

        $business = app(AdminSupplierCreationService::class)->create($admin, [
            'username' => 'manualsupplier01',
            'display_name' => 'Manual Supplier Owner',
            'password' => 'StrongPass123!',
            'password_confirmation' => 'StrongPass123!',
            'contact_type' => 'phone',
            'contact_value' => '771234567',
            'category_ids' => [$this->leafCategory->id],
            'name' => 'Manual Supplier Co',
            'location_name' => 'HQ',
            'location_type' => 'warehouse',
            'timezone' => 'Asia/Aden',
            'country_code' => 'YE',
            'business_contact_type' => 'phone',
            'business_contact_value' => '+967771234567',
        ]);

        $this->assertDatabaseHas('verifications', [
            'business_id' => $business->id,
            'verification_type_code' => 'supplier_approval',
            'status' => 'pending',
        ]);

        $this->assertDatabaseMissing('business_capability_assignments', [
            'business_id' => $business->id,
            'disabled_at' => null,
        ]);
    }

    private function makeAdmin(): User
    {
        $admin = User::factory()->create(['status' => 'active']);

        PlatformRoleAssignment::query()->create([
            'user_id' => $admin->id,
            'role_code' => 'platform_admin',
            'granted_at' => now()->subMinute(),
        ]);

        return $admin;
    }

    private function makeApprovedBuyerBusiness(User $buyer): Business
    {
        $business = Business::query()->create([
            'name' => 'Approved Buyer Shop',
            'status' => 'active',
        ]);

        $business->categories()->attach($this->leafCategory->id);

        $membership = $business->memberships()->create([
            'user_id' => $buyer->id,
            'status' => 'active',
            'joined_at' => now(),
        ]);

        $membership->roles()->attach('owner', [
            'assigned_by_membership_id' => null,
            'assigned_at' => now(),
        ]);

        $business->capabilities()->attach('shop', [
            'enabled_by_membership_id' => null,
            'enabled_at' => now(),
            'disabled_at' => null,
        ]);

        return $business;
    }
}
