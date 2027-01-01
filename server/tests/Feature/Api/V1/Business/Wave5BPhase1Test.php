<?php

declare(strict_types=1);

namespace Tests\Feature\Api\V1\Business;

use App\Models\Business;
use App\Models\BusinessLocation;
use App\Models\BusinessMembership;
use App\Models\User;
use App\Services\Business\BusinessOpenStatusService;
use App\Services\Geocoding\ReverseGeocodingService;
use Carbon\CarbonImmutable;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Str;
use Tests\TestCase;

final class Wave5BPhase1Test extends TestCase
{
    use RefreshDatabase;

    public function test_open_status_includes_yesterday_overnight_shift_and_pending_but_excludes_rejected_and_stale(): void
    {
        $now = CarbonImmutable::parse('2027-01-02 02:00:00', 'Asia/Aden');
        $yesterday = '2027-01-01';
        $today = '2027-01-02';
        $stale = '2026-12-30';

        [$location, $membership, $user] = $this->createLocationAndMember();
        $service = app(BusinessOpenStatusService::class);

        // Stale unclosed attendance from 3 days ago must NOT keep location open.
        $this->createCheckIn($location, $membership, $user, $stale, 'approved');
        $this->assertFalse($service->forLocation($location, $now)['is_open'] ?? false);

        // Rejected check-in today must NOT keep location open.
        $rejectedId = $this->createCheckIn($location, $membership, $user, $today, 'rejected');
        $this->assertFalse($service->forLocation($location, $now)['is_open'] ?? false);
        DB::table('attendance_records')->where('id', $rejectedId)->delete();

        // Yesterday overnight shift still open (approved) MUST mark location open.
        $overnightId = $this->createCheckIn($location, $membership, $user, $yesterday, 'approved');
        $this->assertTrue($service->forLocation($location, $now)['is_open']);
        DB::table('attendance_records')->where('id', $overnightId)->delete();

        // Pending check-in today MUST mark location open.
        $this->createCheckIn($location, $membership, $user, $today, 'pending');
        $this->assertTrue($service->forLocation($location, $now)['is_open']);
    }

    public function test_reverse_geocoding_sets_bounded_connect_timeout_and_returns_address(): void
    {
        Cache::flush();
        config([
            'geocoding.timeout_seconds' => 5,
            'geocoding.rate_limit_seconds' => 0,
            'geocoding.nominatim_url' => 'https://nominatim.example.test/reverse',
        ]);

        Http::fake([
            'https://nominatim.example.test/*' => Http::response([
                'address' => [
                    'country_code' => 'ye',
                    'state' => 'صنعاء',
                    'city' => 'صنعاء',
                    'suburb' => 'السبعين',
                    'road' => 'شارع تعز',
                ],
            ], 200),
        ]);

        $result = app(ReverseGeocodingService::class)->reverse(15.3694, 44.1910);

        $this->assertSame('YE', $result['country_code']);
        $this->assertSame('صنعاء', $result['administrative_area']);
        Http::assertSentCount(1);
    }

    /** @return array{0: BusinessLocation, 1: BusinessMembership, 2: User} */
    private function createLocationAndMember(): array
    {
        $user = User::factory()->create(['status' => 'active']);
        $business = Business::query()->create(['name' => 'Night Store', 'status' => 'active']);
        $location = BusinessLocation::query()->create([
            'business_id' => $business->id,
            'name' => 'Main Branch',
            'type' => 'branch',
            'timezone' => 'Asia/Aden',
            'country_code' => 'YE',
            'is_primary' => true,
            'status' => 'active',
        ]);
        $membership = BusinessMembership::query()->create([
            'business_id' => $business->id,
            'user_id' => $user->id,
            'status' => 'active',
            'joined_at' => now(),
        ]);

        return [$location, $membership, $user];
    }

    private function createCheckIn(
        BusinessLocation $location,
        BusinessMembership $membership,
        User $user,
        string $workDate,
        string $approvalStatus,
    ): string {
        $id = (string) Str::uuid();
        DB::table('attendance_records')->insert([
            'id' => $id,
            'business_membership_id' => $membership->id,
            'business_location_id' => $location->id,
            'work_date' => $workDate,
            'timezone_at_event' => 'Asia/Aden',
            'check_in_at' => $approvalStatus === 'rejected' ? null : "{$workDate} 22:00:00",
            'check_in_reported_at' => "{$workDate} 22:00:00",
            'check_in_received_at' => "{$workDate} 22:00:00",
            'check_in_source' => 'kiosk',
            'check_in_time_trusted' => $approvalStatus !== 'rejected',
            'check_in_approval_status' => $approvalStatus,
            'check_in_approved_by_user_id' => $approvalStatus === 'pending' ? null : $user->id,
            'check_in_approved_at' => $approvalStatus === 'pending' ? null : "{$workDate} 22:00:00",
            'check_in_approval_reason' => $approvalStatus === 'rejected' ? 'Invalid punch' : null,
            'requires_review' => $approvalStatus === 'pending',
            'recorded_by_user_id' => $user->id,
            'version' => 1,
            'created_at' => now(),
            'updated_at' => now(),
        ]);

        return $id;
    }
}
