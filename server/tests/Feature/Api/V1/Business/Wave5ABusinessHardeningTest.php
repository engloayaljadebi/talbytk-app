<?php

declare(strict_types=1);

namespace Tests\Feature\Api\V1\Business;

use App\Models\Business;
use App\Models\BusinessLocation;
use App\Models\BusinessMembership;
use App\Models\BusinessRole;
use App\Models\User;
use App\Services\Business\BusinessContactService;
use App\Services\Business\BusinessLocationService;
use App\Services\Business\BusinessQueryService;
use Database\Seeders\BusinessRoleSeeder;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Validation\ValidationException;
use Tests\TestCase;

final class Wave5ABusinessHardeningTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        $this->seed(BusinessRoleSeeder::class);
    }

    public function test_business_query_service_blocks_inactive_user_and_filters_left_and_inactive_roles(): void
    {
        [$owner, $business, $membership] = $this->createBusinessWithOwner();
        BusinessRole::query()->firstOrCreate(
            ['code' => 'legacy_inactive'],
            ['name_ar' => 'دور معطل', 'is_active' => false],
        );
        $membership->roles()->attach('legacy_inactive', ['assigned_at' => now()]);

        $query = app(BusinessQueryService::class);

        $results = $query->forUser($owner);
        $this->assertCount(1, $results);
        $this->assertSame(['owner'], $results->first()->memberships->first()->roles->pluck('code')->all());

        // Leaving the business excludes the membership.
        $membership->update(['status' => 'left', 'left_at' => now()]);
        $this->assertCount(0, $query->forUser($owner));

        // Suspended user is rejected outright.
        $membership->update(['status' => 'active', 'left_at' => null]);
        $owner->update(['status' => 'suspended']);
        $this->expectException(AuthorizationException::class);
        $query->forUser($owner);
    }

    public function test_contact_service_rejects_non_http_website_schemes(): void
    {
        [$owner, $business] = $this->createBusinessWithOwner();
        $service = app(BusinessContactService::class);

        foreach (['javascript:alert(1)', 'ftp://example.com'] as $badUrl) {
            try {
                $service->createForBusiness($owner, $business->id, [
                    'type' => 'website',
                    'value' => $badUrl,
                ]);
                $this->fail("Expected ValidationException for URL: {$badUrl}");
            } catch (ValidationException) {
                $this->assertTrue(true);
            }
        }

        $created = $service->createForBusiness($owner, $business->id, [
            'type' => 'website',
            'value' => 'https://example.com',
        ]);
        $this->assertSame('https://example.com', $created->value);
    }

    public function test_location_service_blocks_disabling_primary_and_setting_inactive_as_primary(): void
    {
        [$owner, $business] = $this->createBusinessWithOwner();
        $service = app(BusinessLocationService::class);

        $primary = BusinessLocation::query()->create([
            'business_id' => $business->id,
            'name' => 'Main',
            'type' => 'branch',
            'timezone' => 'Asia/Aden',
            'country_code' => 'YE',
            'is_primary' => true,
            'status' => 'active',
        ]);

        $inactive = BusinessLocation::query()->create([
            'business_id' => $business->id,
            'name' => 'Closed Branch',
            'type' => 'branch',
            'timezone' => 'Asia/Aden',
            'country_code' => 'YE',
            'is_primary' => false,
            'status' => 'closed',
        ]);

        try {
            $service->update($owner, $business->id, $primary->id, ['status' => 'closed']);
            $this->fail('Expected ValidationException when disabling primary location.');
        } catch (ValidationException) {
            $this->assertSame('active', $primary->fresh()->status);
        }

        $this->expectException(ValidationException::class);
        $service->setPrimary($owner, $business->id, $inactive->id);
    }

    /** @return array{0: User, 1: Business, 2: BusinessMembership} */
    private function createBusinessWithOwner(): array
    {
        $owner = User::factory()->create(['status' => 'active']);
        $business = Business::query()->create(['name' => 'Test Store', 'status' => 'active']);
        $membership = BusinessMembership::query()->create([
            'business_id' => $business->id,
            'user_id' => $owner->id,
            'status' => 'active',
            'joined_at' => now(),
        ]);
        $membership->roles()->attach('owner', ['assigned_at' => now()]);

        return [$owner, $business, $membership];
    }
}
