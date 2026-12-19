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

    public function test_restore_is_business_scoped_and_keyset_paginated(): void
    {
        $this->enableAttendanceApis();
        $ctx = $this->seedContext();
        $businessId = $ctx['business']->id;
        $workDate = '2026-12-06';

        $events = [];
        for ($i = 0; $i < 101; $i++) {
            $clientId = (string) Str::uuid();
            $events[] = [
                'business_id' => $businessId,
                'actor_user_id' => $ctx['owner']->id,
                'idempotency_key' => "attendance:check_out:{$clientId}",
                'client_attendance_id' => $clientId,
                'operation' => 'check_out',
                'payload_sha256' => hash('sha256', "restore-event-{$i}"),
                'attendance_record_id' => null,
                'accepted_version' => 1,
                'accepted_at' => CarbonImmutable::parse('2026-12-06 12:00:00', 'UTC'),
                'business_membership_id' => $ctx['staffMembership']->id,
                'business_location_id' => $ctx['location']->id,
                'timezone_at_event' => 'UTC',
                'work_date' => $workDate,
                'reported_at' => CarbonImmutable::parse('2026-12-06 11:00:00', 'UTC'),
                'source' => 'kiosk',
                'server_attendance_id_at_accept' => null,
            ];
        }
        DB::table('attendance_sync_receipts')->insert($events);

        Sanctum::actingAs($ctx['outsider']);
        $this->get("/api/v1/businesses/{$businessId}/attendance/restore", ['Accept' => 'application/json'])
            ->assertForbidden();

        Sanctum::actingAs($ctx['owner']);
        $first = $this->get(
            "/api/v1/businesses/{$businessId}/attendance/restore?from_work_date={$workDate}&to_work_date={$workDate}",
            ['Accept' => 'application/json'],
        )->assertOk()->json();
        $this->assertTrue($first['complete']);
        $this->assertSame(100, count($first['events']));
        $this->assertTrue($first['has_more']);
        $this->assertNotEmpty($first['next_cursor']);
        $this->assertSame([], $first['records']);

        $second = $this->get(
            "/api/v1/businesses/{$businessId}/attendance/restore?from_work_date={$workDate}&to_work_date={$workDate}&cursor=".urlencode($first['next_cursor']),
            ['Accept' => 'application/json'],
        )->assertOk()->json();
        $this->assertCount(1, $second['events']);
        $this->assertFalse($second['has_more']);
        $this->assertNull($second['next_cursor']);

        $this->get(
            "/api/v1/businesses/{$businessId}/attendance/restore?cursor=".urlencode($first['next_cursor']),
            ['Accept' => 'application/json'],
        )->assertStatus(422);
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

    public function test_backup_sync_accepts_out_of_order_future_events_and_preserves_audited_corrections(): void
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

        Sanctum::actingAs($ctx['owner']);

        // A missing schedule does not prevent backup ingestion.
        $snapshot = $this->get(
            "/api/v1/businesses/{$businessId}/attendance/snapshot",
            ['Accept' => 'application/json'],
        )
            ->assertOk()
            ->json();
        $this->assertTrue($snapshot['complete']);
        $this->assertSame($locationId, $snapshot['location']['id']);
        $this->assertCount(0, $snapshot['schedules']);

        DB::table('business_locations')->where('id', $locationId)->update(['status' => 'temporarily_closed']);
        DB::table('business_memberships')->where('id', $staffMembershipId)->update(['status' => 'suspended']);

        $clientAttendanceId = (string) Str::uuid();
        $checkInKey = "attendance:check_in:{$clientAttendanceId}";
        $checkOutKey = "attendance:check_out:{$clientAttendanceId}";

        $checkOutPayload = [
            'schema_version' => 1,
            'idempotency_key' => $checkOutKey,
            'client_attendance_id' => $clientAttendanceId,
            'business_membership_id' => $staffMembershipId,
            'business_location_id' => $locationId,
            'timezone_at_event' => 'America/New_York',
            'work_date' => $workDate,
            'operation' => 'check_out',
            'reported_at' => '2026-12-06T17:00:00Z',
            'source' => 'kiosk',
        ];

        // Checkout received first is persisted as an unpaired backup event.
        $earlyOutReceipt = $this->postJson(
            "/api/v1/businesses/{$businessId}/attendance/events",
            $checkOutPayload,
        )->assertOk()->json();
        $this->assertNull($earlyOutReceipt['server_attendance_id']);
        $this->assertSame(1, $earlyOutReceipt['accepted_version']);
        $earlyOutReplay = $this->postJson(
            "/api/v1/businesses/{$businessId}/attendance/events",
            $checkOutPayload,
        )->assertOk()->assertJson(['replayed' => true])->json();
        $this->assertSame($earlyOutReceipt['server_event_id'], $earlyOutReplay['server_event_id']);
        $this->assertSame($earlyOutReceipt['accepted_at'], $earlyOutReplay['accepted_at']);

        $checkInPayload = [
            'schema_version' => 1,
            'idempotency_key' => $checkInKey,
            'client_attendance_id' => $clientAttendanceId,
            'business_membership_id' => $staffMembershipId,
            'business_location_id' => $locationId,
            'timezone_at_event' => 'America/New_York',
            'work_date' => $workDate,
            'operation' => 'check_in',
            'reported_at' => '2026-12-06T13:00:00Z',
            'source' => 'kiosk',
        ];

        // Later check-in links the orphan checkout and materializes an approved row.
        $inReceipt = $this->postJson("/api/v1/businesses/{$businessId}/attendance/events", $checkInPayload)
            ->assertOk()
            ->json();
        $this->assertSame(2, $inReceipt['accepted_version']);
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

        // The original checkout receipt remains stable after it is linked.
        $outReceipt = $this->postJson("/api/v1/businesses/{$businessId}/attendance/events", $checkOutPayload)
            ->assertOk()
            ->json();
        $this->assertTrue($outReceipt['replayed']);
        $this->assertSame(1, $outReceipt['accepted_version']);
        $this->assertNull($outReceipt['server_attendance_id']);

        // History returns the approved, trusted projection with both receipts.
        $history = $this->get(
            "/api/v1/businesses/{$businessId}/attendance/history?from_work_date={$workDate}&to_work_date={$workDate}",
            ['Accept' => 'application/json'],
        )
            ->assertOk()
            ->json();
        $this->assertSame(1, $history['record_count']);
        $record = $history['records'][0];
        $this->assertSame('2026-12-06T13:00:00Z', $record['check_in_at']);
        $this->assertSame('2026-12-06T17:00:00Z', $record['check_out_at']);
        $this->assertTrue($record['check_in_time_trusted']);
        $this->assertTrue($record['check_out_time_trusted']);
        $this->assertSame('approved', $record['check_in_approval_status']);
        $this->assertSame('approved', $record['check_out_approval_status']);
        $this->assertFalse($record['requires_review']);
        $this->assertCount(2, $record['receipts']);

        $restore = $this->get(
            "/api/v1/businesses/{$businessId}/attendance/restore?from_work_date={$workDate}&to_work_date={$workDate}",
            ['Accept' => 'application/json'],
        )->assertOk()->json();
        $this->assertCount(2, $restore['events']);
        $this->assertCount(1, $restore['records']);
        $restoredCheckout = collect($restore['events'])->firstWhere('operation', 'check_out');
        $this->assertSame($serverRecordId, $restoredCheckout['attendance_record_id']);
        $this->assertNull($restoredCheckout['server_attendance_id_at_accept']);
        $this->assertTrue($restore['records'][0]['check_in_time_trusted']);

        // Manual correction remains versioned and auditable, but is no longer an approval gate.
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

        $this->travelTo(CarbonImmutable::parse('2026-12-06 18:00:00', 'UTC'));
        $this->postJson(
            "/api/v1/businesses/{$businessId}/attendance/records/{$serverRecordId}/review",
            [
                'event' => 'check_in',
                'decision' => 'correct',
                'expected_version' => 2,
                'reason' => 'تصحيح وقت البصمة الرسمي',
                'official_at' => '2026-12-06T13:15:00Z',
            ],
        )
            ->assertOk()
            ->assertJson(['version' => 3]);

        $updatedHistory = $this->get(
            "/api/v1/businesses/{$businessId}/attendance/history?from_work_date={$workDate}&to_work_date={$workDate}",
            ['Accept' => 'application/json'],
        )
            ->assertOk()
            ->json();
        $updated = $updatedHistory['records'][0];
        $this->assertSame('2026-12-06T13:00:00Z', $updated['check_in_reported_at']);
        $this->assertSame('2026-12-06T13:15:00Z', $updated['check_in_at']);
        $this->assertSame('approved', $updated['check_in_approval_status']);
        $this->assertSame('تصحيح وقت البصمة الرسمي', $updated['correction_reason']);
    }

    public function test_multiple_periods_keep_independent_ids_and_reject_a_second_open_period(): void
    {
        $this->enableAttendanceApis();
        $ctx = $this->seedContext();
        $businessId = $ctx['business']->id;
        $membershipId = $ctx['staffMembership']->id;
        $locationId = $ctx['location']->id;
        $workDate = '2026-12-20';

        $this->travelTo(CarbonImmutable::parse('2026-12-20 23:00:00', 'UTC'));
        Sanctum::actingAs($ctx['owner']);

        $event = static fn (string $clientId, string $operation, string $at): array => [
            'schema_version' => 1,
            'idempotency_key' => "attendance:{$operation}:{$clientId}",
            'client_attendance_id' => $clientId,
            'business_membership_id' => $membershipId,
            'business_location_id' => $locationId,
            'timezone_at_event' => 'UTC',
            'work_date' => $workDate,
            'operation' => $operation,
            'reported_at' => "2026-12-20T{$at}:00Z",
            'source' => 'kiosk',
        ];
        $send = fn (array $payload) => $this->postJson(
            "/api/v1/businesses/{$businessId}/attendance/events",
            $payload,
        );

        $periods = [
            ['08:00', '12:00'],
            ['12:30', '15:00'],
            ['16:00', '18:00'],
        ];
        $recordIds = [];
        foreach ($periods as [$checkInAt, $checkOutAt]) {
            $clientId = (string) Str::uuid();
            $checkIn = $event($clientId, 'check_in', $checkInAt);
            $checkInReceipt = $send($checkIn)->assertOk()->json();
            $recordId = $checkInReceipt['server_attendance_id'];
            $recordIds[] = $recordId;

            $send($event((string) Str::uuid(), 'check_in', $checkInAt))
                ->assertStatus(409)
                ->assertJson(['code' => 'attendance_period_open']);

            $this->assertTrue($send($checkIn)->assertOk()->json()['replayed']);
            $checkOut = $event($clientId, 'check_out', $checkOutAt);
            $checkOutReceipt = $send($checkOut)->assertOk()->json();
            $this->assertSame($recordId, $checkOutReceipt['server_attendance_id']);
            $this->assertSame(
                $recordId,
                $send($checkOut)->assertOk()->json()['server_attendance_id'],
            );
        }

        $this->assertCount(3, array_unique($recordIds));
        $this->assertSame(
            3,
            DB::table('attendance_records')
                ->where('business_membership_id', $membershipId)
                ->where('work_date', $workDate)
                ->count(),
        );

        $history = $this->get(
            "/api/v1/businesses/{$businessId}/attendance/history?from_work_date={$workDate}&to_work_date={$workDate}",
            ['Accept' => 'application/json'],
        )->assertOk()->json();
        $this->assertCount(3, $history['records']);
        $this->assertCount(
            3,
            array_unique(array_column($history['records'], 'server_attendance_id')),
        );

        $restore = $this->get(
            "/api/v1/businesses/{$businessId}/attendance/restore?from_work_date={$workDate}&to_work_date={$workDate}",
            ['Accept' => 'application/json'],
        )->assertOk()->json();
        $this->assertCount(6, $restore['events']);
        $this->assertCount(3, $restore['records']);
        foreach ($restore['records'] as $record) {
            $recordEvents = array_values(array_filter(
                $restore['events'],
                fn (array $item): bool => $item['attendance_record_id'] === $record['server_attendance_id'],
            ));
            $this->assertCount(2, $recordEvents);
            $this->assertSame(
                ['check_in', 'check_out'],
                array_column($recordEvents, 'operation'),
            );
        }
    }
}
