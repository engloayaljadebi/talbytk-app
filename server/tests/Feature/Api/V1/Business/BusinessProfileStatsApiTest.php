<?php

namespace Tests\Feature\Api\V1\Business;

use App\Enums\Attendance\AttendanceSource;
use App\Models\AttendanceRecord;
use App\Models\Business;
use App\Models\BusinessDayOverride;
use App\Models\BusinessHour;
use App\Models\BusinessLocation;
use App\Models\User;
use App\Services\Business\BusinessOpenStatusService;
use Carbon\CarbonImmutable;
use Database\Seeders\BusinessCapabilitySeeder;
use Database\Seeders\BusinessRoleSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class BusinessProfileStatsApiTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        $this->seed(BusinessRoleSeeder::class);
        $this->seed(BusinessCapabilitySeeder::class);
    }

    public function test_business_read_endpoints_include_followers_count_and_open_status(): void
    {
        $owner = User::factory()->create();
        $followerA = User::factory()->create();
        $followerB = User::factory()->create();

        $business = Business::query()->create([
            'name' => 'متجر الاختبار',
            'status' => 'active',
        ]);

        $membership = $business->memberships()->create([
            'user_id' => $owner->id,
            'status' => 'active',
            'joined_at' => now(),
        ]);
        $membership->roles()->attach('owner', ['assigned_at' => now()]);

        BusinessLocation::query()->create([
            'business_id' => $business->id,
            'name' => 'الفرع الرئيسي',
            'type' => 'store',
            'timezone' => 'Asia/Aden',
            'country_code' => 'YE',
            'is_primary' => true,
            'status' => 'active',
        ]);

        $business->followers()->attach([$followerA->id, $followerB->id]);

        Sanctum::actingAs($owner);

        $this->getJson('/api/v1/businesses')
            ->assertOk()
            ->assertJsonPath('data.0.followers_count', 2)
            ->assertJsonPath('data.0.open_status.is_open', null)
            ->assertJsonPath('data.0.open_status.has_hours', false)
            ->assertJsonPath('data.0.open_status.timezone', 'Asia/Aden');

        $this->getJson("/api/v1/businesses/{$business->id}")
            ->assertOk()
            ->assertJsonPath('data.followers_count', 2)
            ->assertJsonPath('data.open_status.is_open', null)
            ->assertJsonPath('data.open_status.has_hours', false);
    }

    public function test_open_status_service_handles_weekly_hours_overnight_and_overrides(): void
    {
        $business = Business::query()->create([
            'name' => 'متجر الدوام',
            'status' => 'active',
        ]);

        $location = BusinessLocation::query()->create([
            'business_id' => $business->id,
            'name' => 'الفرع الرئيسي',
            'type' => 'store',
            'timezone' => 'Asia/Aden',
            'country_code' => 'YE',
            'is_primary' => true,
            'status' => 'active',
        ]);

        // Monday (ISO 1): 09:00 -> 17:00
        BusinessHour::query()->create([
            'business_location_id' => $location->id,
            'day_of_week' => 1,
            'opens_at' => '09:00:00',
            'closes_at' => '17:00:00',
            'end_day_offset' => 0,
        ]);

        // Tuesday (ISO 2): overnight 22:00 -> 02:00 Wednesday
        BusinessHour::query()->create([
            'business_location_id' => $location->id,
            'day_of_week' => 2,
            'opens_at' => '22:00:00',
            'closes_at' => '02:00:00',
            'end_day_offset' => 1,
        ]);

        $service = app(BusinessOpenStatusService::class);

        // Monday 10:00 -> open
        $this->assertTrue(
            $service->forLocation(
                $location,
                CarbonImmutable::parse('2026-01-05 10:00:00', 'Asia/Aden'),
            )['is_open'],
        );

        // Monday 18:00 -> closed
        $this->assertFalse(
            $service->forLocation(
                $location,
                CarbonImmutable::parse('2026-01-05 18:00:00', 'Asia/Aden'),
            )['is_open'],
        );

        // Wednesday 01:00 (from Tuesday overnight) -> open
        $this->assertTrue(
            $service->forLocation(
                $location,
                CarbonImmutable::parse('2026-01-07 01:00:00', 'Asia/Aden'),
            )['is_open'],
        );

        // Day override: close Monday 2026-01-05
        BusinessDayOverride::query()->create([
            'business_location_id' => $location->id,
            'date' => '2026-01-05',
            'mode' => 'closed',
            'reason' => 'إجازة',
        ]);

        $this->assertFalse(
            $service->forLocation(
                $location->fresh(),
                CarbonImmutable::parse('2026-01-05 10:00:00', 'Asia/Aden'),
            )['is_open'],
        );
    }

    public function test_open_status_service_treats_location_as_open_when_staff_checked_in_today(): void
    {
        $owner = User::factory()->create();
        $business = Business::query()->create([
            'name' => 'متجر الحضور',
            'status' => 'active',
        ]);

        $membership = $business->memberships()->create([
            'user_id' => $owner->id,
            'status' => 'active',
            'joined_at' => now(),
        ]);

        $location = BusinessLocation::query()->create([
            'business_id' => $business->id,
            'name' => 'الفرع الرئيسي',
            'type' => 'store',
            'timezone' => 'Asia/Aden',
            'country_code' => 'YE',
            'is_primary' => true,
            'status' => 'active',
        ]);

        $service = app(BusinessOpenStatusService::class);
        $today = CarbonImmutable::parse('2026-01-06 11:00:00', 'Asia/Aden');

        // Unclosed record from yesterday should not mark today as open.
        $yesterdayRecord = AttendanceRecord::query()->create([
            'business_membership_id' => $membership->id,
            'business_location_id' => $location->id,
            'work_date' => '2026-01-05',
            'check_in_at' => CarbonImmutable::parse('2026-01-05 09:00:00', 'Asia/Aden'),
            'check_in_source' => AttendanceSource::Kiosk,
            'check_out_at' => null,
            'recorded_by_user_id' => $owner->id,
        ]);

        $this->assertNull($service->forLocation($location, $today)['is_open']);
        $this->assertFalse($service->forLocation($location, $today)['has_hours']);

        // Staff checked in today without checking out -> open.
        $yesterdayRecord->delete();
        $todayRecord = AttendanceRecord::query()->create([
            'business_membership_id' => $membership->id,
            'business_location_id' => $location->id,
            'work_date' => '2026-01-06',
            'check_in_at' => CarbonImmutable::parse('2026-01-06 08:30:00', 'Asia/Aden'),
            'check_in_source' => AttendanceSource::Kiosk,
            'check_out_at' => null,
            'recorded_by_user_id' => $owner->id,
        ]);

        $openStatus = $service->forLocation($location, $today);
        $this->assertTrue($openStatus['is_open']);
        $this->assertTrue($openStatus['has_hours']);

        // Once staff checks out and no business hours exist -> unknown (null).
        $todayRecord->update([
            'check_out_at' => CarbonImmutable::parse('2026-01-06 10:45:00', 'Asia/Aden'),
            'check_out_source' => AttendanceSource::Kiosk,
        ]);

        $afterCheckout = $service->forLocation($location, $today);
        $this->assertNull($afterCheckout['is_open']);
        $this->assertFalse($afterCheckout['has_hours']);
    }
}
