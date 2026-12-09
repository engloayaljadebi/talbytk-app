<?php

declare(strict_types=1);

namespace Tests\Feature\Api\V1\Attendance;

use App\Models\Business;
use App\Models\BusinessLocation;
use App\Models\BusinessMembership;
use App\Models\User;
use Carbon\CarbonImmutable;
use Database\Seeders\BusinessRoleSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

final class AttendanceApiIntegrationTest extends TestCase
{
    use RefreshDatabase;

    private function enableAttendanceApis(): void
    {
        config([
            'attendance.pin_api_enabled' => true,
            'attendance.pin_pepper' => str_repeat('P', 32),
            'attendance_calendar.api_enabled' => true,
            'attendance_events.api_enabled' => true,
            'attendance_read.api_enabled' => true,
        ]);
    }

    /**
     * @return array{
     *   business: Business,
     *   location: BusinessLocation,
     *   owner: User,
     *   manager: User,
     *   staff: User,
     *   outsider: User,
     *   ownerMembership: BusinessMembership,
     *   managerMembership: BusinessMembership,
     *   staffMembership: BusinessMembership
     * }
     */
    private function seedContext(): array
    {
        $this->seed(BusinessRoleSeeder::class);

        $business = Business::create(['name' => 'نشاط الحضور التجريبي', 'status' => 'active']);
        $location = $business->locations()->create([
            'name' => 'الفرع الرئيسي',
            'type' => 'branch',
            'is_primary' => true,
            'status' => 'active',
            'timezone' => 'UTC',
            'country_code' => 'YE',
        ]);

        $owner = User::factory()->create(['status' => 'active']);
        $manager = User::factory()->create(['status' => 'active']);
        $staff = User::factory()->create(['status' => 'active']);
        $outsider = User::factory()->create(['status' => 'active']);

        $ownerMembership = $business->memberships()->create([
            'user_id' => $owner->id,
            'status' => 'active',
        ]);
        $managerMembership = $business->memberships()->create([
            'user_id' => $manager->id,
            'status' => 'active',
        ]);
        $staffMembership = $business->memberships()->create([
            'user_id' => $staff->id,
            'status' => 'active',
        ]);

        DB::table('membership_roles')->insert([
            [
                'membership_id' => $ownerMembership->id,
                'role_code' => 'owner',
                'assigned_at' => now(),
            ],
            [
                'membership_id' => $managerMembership->id,
                'role_code' => 'manager',
                'assigned_at' => now(),
            ],
            [
                'membership_id' => $staffMembership->id,
                'role_code' => 'staff',
                'assigned_at' => now(),
            ],
        ]);

        return compact(
            'business',
            'location',
            'owner',
            'manager',
            'staff',
            'outsider',
            'ownerMembership',
            'managerMembership',
            'staffMembership',
        );
    }

    public function test_disabled_flags_return_503_and_unauthenticated_returns_401(): void
    {
        $ctx = $this->seedContext();
        $businessId = $ctx['business']->id;

        $this->get("/api/v1/businesses/{$businessId}/attendance/snapshot", ['Accept' => 'application/json'])
            ->assertUnauthorized();

        Sanctum::actingAs($ctx['owner']);

        $this->get("/api/v1/businesses/{$businessId}/attendance/snapshot", ['Accept' => 'application/json'])
            ->assertStatus(503);
    }

    public function test_authorization_isolates_staff_outsider_and_manager_hierarchy(): void
    {
        $this->enableAttendanceApis();
        $ctx = $this->seedContext();
        $businessId = $ctx['business']->id;

        Sanctum::actingAs($ctx['staff']);
        $this->get("/api/v1/businesses/{$businessId}/attendance/snapshot", ['Accept' => 'application/json'])
            ->assertForbidden();

        Sanctum::actingAs($ctx['outsider']);
        $this->get("/api/v1/businesses/{$businessId}/attendance/snapshot", ['Accept' => 'application/json'])
            ->assertForbidden();

        // Manager cannot overwrite owner's PIN.
        Sanctum::actingAs($ctx['manager']);
        $this->putJson(
            "/api/v1/businesses/{$businessId}/attendance/memberships/{$ctx['ownerMembership']->id}/pin",
            ['pin' => '1234'],
        )->assertForbidden();
    }

    public function test_pin_set_provision_lockout_and_revoke_lifecycle(): void
    {
        $this->enableAttendanceApis();
        $ctx = $this->seedContext();
        $businessId = $ctx['business']->id;
        $staffMembershipId = $ctx['staffMembership']->id;

        Sanctum::actingAs($ctx['owner']);

        $this->putJson(
            "/api/v1/businesses/{$businessId}/attendance/memberships/{$staffMembershipId}/pin",
            ['pin' => '0456'],
        )
            ->assertOk()
            ->assertJson(['pin_version' => 1]);

        $provision = $this->postJson(
            "/api/v1/businesses/{$businessId}/attendance/memberships/{$staffMembershipId}/pin/provision",
            ['pin' => '0456'],
        )
            ->assertOk()
            ->json();

        $this->assertSame(1, $provision['schema']);
        $this->assertSame(600000, $provision['iterations']);
        $this->assertSame($ctx['owner']->id, $provision['owner_user_id']);
        $this->assertSame($businessId, $provision['business_id']);
        $this->assertSame($staffMembershipId, $provision['membership_id']);
        $this->assertSame(1, $provision['pin_version']);
        $this->assertGreaterThan($provision['issued_at_ms'], $provision['expires_at_ms']);

        // 5 consecutive wrong attempts lock out further provisioning even with the right PIN.
        for ($i = 0; $i < 5; $i++) {
            $this->postJson(
                "/api/v1/businesses/{$businessId}/attendance/memberships/{$staffMembershipId}/pin/provision",
                ['pin' => '9999'],
            )->assertStatus(422);
        }

        $this->postJson(
            "/api/v1/businesses/{$businessId}/attendance/memberships/{$staffMembershipId}/pin/provision",
            ['pin' => '0456'],
        )->assertStatus(422);

        $this->delete(
            "/api/v1/businesses/{$businessId}/attendance/memberships/{$staffMembershipId}/pin",
            [],
            ['Accept' => 'application/json'],
        )
            ->assertOk()
            ->assertJson(['pin_version' => 2]);

        $snapshot = $this->get(
            "/api/v1/businesses/{$businessId}/attendance/snapshot",
            ['Accept' => 'application/json'],
        )
            ->assertOk()
            ->json();
        $staffSnap = collect($snapshot['memberships'])
            ->firstWhere('business_membership_id', $staffMembershipId);
        $this->assertFalse($staffSnap['pin_enrolled']);
        $this->assertSame(2, $staffSnap['attendance_pin_version']);
        $this->assertSame($ctx['staff']->display_name, $staffSnap['display_name']);
        $this->assertSame($ctx['staff']->username, $staffSnap['username']);
    }

    public function test_calendar_snapshot_offline_sync_idempotency_history_and_review(): void
    {
        $this->enableAttendanceApis();
        $ctx = $this->seedContext();
        $businessId = $ctx['business']->id;
        $locationId = $ctx['location']->id;
        $staffMembershipId = $ctx['staffMembership']->id;

        // Freeze time cleanly inside the middle of the UTC day so check-in,
        // check-out, and correction timestamps all fall on the same work date.
        $this->travelTo(CarbonImmutable::parse('2026-12-06 12:00:00', 'UTC'));
        $workDate = '2026-12-06';
        $dayOfWeek = (int) (new \DateTimeImmutable($workDate, new \DateTimeZone('UTC')))->format('N');

        Sanctum::actingAs($ctx['owner']);

        // 1. Create schedule covering 00:00:00..23:59:59 UTC on that day.
        $scheduleResp = $this->postJson(
            "/api/v1/businesses/{$businessId}/attendance/memberships/{$staffMembershipId}/schedules",
            [
                'day_of_week' => $dayOfWeek,
                'is_rest_day' => false,
                'starts_at' => '00:00:00',
                'ends_at' => '23:59:59',
                'end_day_offset' => 0,
                'effective_from' => $workDate,
            ],
        )->assertCreated();
        $this->assertSame(1, $scheduleResp->json('version'));

        // 2. Snapshot reflects location, memberships, and schedule.
        $snapshot = $this->get(
            "/api/v1/businesses/{$businessId}/attendance/snapshot",
            ['Accept' => 'application/json'],
        )
            ->assertOk()
            ->json();
        $this->assertTrue($snapshot['complete']);
        $this->assertSame($locationId, $snapshot['location']['id']);
        $this->assertCount(1, $snapshot['schedules']);

        $clientAttendanceId = (string) Str::uuid();
        $checkInKey = "attendance:check_in:{$clientAttendanceId}";
        $checkOutKey = "attendance:check_out:{$clientAttendanceId}";

        $checkOutPayload = [
            'schema_version' => 1,
            'idempotency_key' => $checkOutKey,
            'client_attendance_id' => $clientAttendanceId,
            'business_membership_id' => $staffMembershipId,
            'business_location_id' => $locationId,
            'timezone_at_event' => 'UTC',
            'work_date' => $workDate,
            'operation' => 'check_out',
            'reported_at' => '2026-12-06T11:00:00Z',
            'source' => 'kiosk',
            'requires_review' => true,
        ];

        // 3. Checkout before check-in is rejected with 409 check_in_dependency_required.
        $this->postJson("/api/v1/businesses/{$businessId}/attendance/events", $checkOutPayload)
            ->assertStatus(409)
            ->assertJson(['code' => 'check_in_dependency_required']);

        $checkInPayload = [
            'schema_version' => 1,
            'idempotency_key' => $checkInKey,
            'client_attendance_id' => $clientAttendanceId,
            'business_membership_id' => $staffMembershipId,
            'business_location_id' => $locationId,
            'timezone_at_event' => 'UTC',
            'work_date' => $workDate,
            'operation' => 'check_in',
            'reported_at' => '2026-12-06T08:00:00Z',
            'source' => 'kiosk',
            'requires_review' => true,
        ];

        // 4. Sync check-in -> accepted_version 1, replayed false.
        $inReceipt = $this->postJson("/api/v1/businesses/{$businessId}/attendance/events", $checkInPayload)
            ->assertOk()
            ->json();
        $this->assertSame(1, $inReceipt['accepted_version']);
        $this->assertFalse($inReceipt['replayed']);
        $serverRecordId = $inReceipt['server_attendance_id'];

        // 5. Idempotent replay returns identical receipt with replayed = true.
        $replayed = $this->postJson("/api/v1/businesses/{$businessId}/attendance/events", $checkInPayload)
            ->assertOk()
            ->json();
        $this->assertTrue($replayed['replayed']);
        $this->assertSame($serverRecordId, $replayed['server_attendance_id']);

        // 6. Conflicting payload on same idempotency key returns 409 idempotency_conflict.
        $conflicting = $checkInPayload;
        $conflicting['reported_at'] = '2026-12-06T08:05:00Z';
        $this->postJson("/api/v1/businesses/{$businessId}/attendance/events", $conflicting)
            ->assertStatus(409)
            ->assertJson(['code' => 'idempotency_conflict']);

        // 7. Sync checkout -> accepted_version 2.
        $outReceipt = $this->postJson("/api/v1/businesses/{$businessId}/attendance/events", $checkOutPayload)
            ->assertOk()
            ->json();
        $this->assertSame(2, $outReceipt['accepted_version']);
        $this->assertSame($serverRecordId, $outReceipt['server_attendance_id']);

        // 8. History returns the record with both receipts and untrusted pending review status.
        $history = $this->get(
            "/api/v1/businesses/{$businessId}/attendance/history?from_work_date={$workDate}&to_work_date={$workDate}",
            ['Accept' => 'application/json'],
        )
            ->assertOk()
            ->json();
        $this->assertSame(1, $history['record_count']);
        $record = $history['records'][0];
        $this->assertNull($record['check_in_at']);
        $this->assertFalse($record['check_in_time_trusted']);
        $this->assertSame('pending', $record['check_in_approval_status']);
        $this->assertCount(2, $record['receipts']);

        // 9. Manager review: stale version rejected with 409; valid approval & correction succeed.
        $this->postJson(
            "/api/v1/businesses/{$businessId}/attendance/records/{$serverRecordId}/review",
            [
                'event' => 'check_in',
                'decision' => 'approve',
                'expected_version' => 1,
            ],
        )
            ->assertStatus(409)
            ->assertJson(['code' => 'stale_attendance_version']);

        $this->postJson(
            "/api/v1/businesses/{$businessId}/attendance/records/{$serverRecordId}/review",
            [
                'event' => 'check_in',
                'decision' => 'approve',
                'expected_version' => 2,
            ],
        )
            ->assertOk()
            ->assertJson(['version' => 3]);

        $this->postJson(
            "/api/v1/businesses/{$businessId}/attendance/records/{$serverRecordId}/review",
            [
                'event' => 'check_in',
                'decision' => 'correct',
                'expected_version' => 3,
                'reason' => 'تصحيح وقت البصمة الرسمي',
                'official_at' => '2026-12-06T08:15:00Z',
            ],
        )
            ->assertOk()
            ->assertJson(['version' => 4]);

        $updatedHistory = $this->get(
            "/api/v1/businesses/{$businessId}/attendance/history?from_work_date={$workDate}&to_work_date={$workDate}",
            ['Accept' => 'application/json'],
        )
            ->assertOk()
            ->json();
        $updated = $updatedHistory['records'][0];
        $this->assertSame('2026-12-06T08:00:00Z', $updated['check_in_reported_at']);
        $this->assertSame('2026-12-06T08:15:00Z', $updated['check_in_at']);
        $this->assertSame('approved', $updated['check_in_approval_status']);
        $this->assertSame('تصحيح وقت البصمة الرسمي', $updated['correction_reason']);
    }
}
