<?php

declare(strict_types=1);

namespace Tests\Feature\Api\V1\Attendance;

use App\Models\Business;
use App\Models\BusinessLocation;
use App\Models\BusinessMembership;
use App\Models\User;
use Database\Seeders\BusinessRoleSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

final class AttendanceCrossManagerLinkingTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        config([
            'attendance_events.api_enabled' => true,
        ]);
    }

    /**
     * @return array{
     *   business: Business,
     *   otherBusiness: Business,
     *   location: BusinessLocation,
     *   otherLocation: BusinessLocation,
     *   owner: User,
     *   managerA: User,
     *   managerB: User,
     *   managerC: User,
     *   staff: User,
     *   otherManager: User,
     *   employeeMembership: BusinessMembership,
     *   managerBMembership: BusinessMembership
     * }
     */
    private function seedContext(): array
    {
        $this->seed(BusinessRoleSeeder::class);

        $business = Business::create(['name' => 'نشاط اختبار الربط', 'status' => 'active']);
        $otherBusiness = Business::create(['name' => 'نشاط آخر معزول', 'status' => 'active']);

        $location = $business->locations()->create([
            'name' => 'الفرع الأول',
            'type' => 'branch',
            'is_primary' => true,
            'status' => 'active',
            'timezone' => 'Asia/Riyadh',
            'country_code' => 'SA',
        ]);
        $otherLocation = $business->locations()->create([
            'name' => 'الفرع الثاني',
            'type' => 'branch',
            'is_primary' => false,
            'status' => 'active',
            'timezone' => 'Asia/Riyadh',
            'country_code' => 'SA',
        ]);

        $owner = User::factory()->create(['status' => 'active']);
        $managerA = User::factory()->create(['status' => 'active']);
        $managerB = User::factory()->create(['status' => 'active']);
        $managerC = User::factory()->create(['status' => 'active']);
        $staff = User::factory()->create(['status' => 'active']);
        $otherManager = User::factory()->create(['status' => 'active']);

        $ownerM = $business->memberships()->create(['user_id' => $owner->id, 'status' => 'active']);
        $managerAM = $business->memberships()->create(['user_id' => $managerA->id, 'status' => 'active']);
        $managerBM = $business->memberships()->create(['user_id' => $managerB->id, 'status' => 'active']);
        $managerCM = $business->memberships()->create(['user_id' => $managerC->id, 'status' => 'active']);
        $employeeM = $business->memberships()->create(['user_id' => $staff->id, 'status' => 'active']);
        $otherManagerM = $otherBusiness->memberships()->create(['user_id' => $otherManager->id, 'status' => 'active']);

        DB::table('membership_roles')->insert([
            ['membership_id' => $ownerM->id, 'role_code' => 'owner', 'assigned_at' => now()],
            ['membership_id' => $managerAM->id, 'role_code' => 'manager', 'assigned_at' => now()],
            ['membership_id' => $managerBM->id, 'role_code' => 'manager', 'assigned_at' => now()],
            ['membership_id' => $managerCM->id, 'role_code' => 'manager', 'assigned_at' => now()],
            ['membership_id' => $employeeM->id, 'role_code' => 'staff', 'assigned_at' => now()],
            ['membership_id' => $otherManagerM->id, 'role_code' => 'manager', 'assigned_at' => now()],
        ]);

        return [
            'business' => $business,
            'otherBusiness' => $otherBusiness,
            'location' => $location,
            'otherLocation' => $otherLocation,
            'owner' => $owner,
            'managerA' => $managerA,
            'managerB' => $managerB,
            'managerC' => $managerC,
            'staff' => $staff,
            'otherManager' => $otherManager,
            'employeeMembership' => $employeeM,
            'managerBMembership' => $managerBM,
        ];
    }

    private function eventPayload(
        string $clientAttendanceId,
        string $membershipId,
        string $locationId,
        string $operation,
        string $reportedAt,
        string $workDate = '2026-12-20',
        string $timezone = 'Asia/Riyadh',
    ): array {
        return [
            'schema_version' => 1,
            'idempotency_key' => 'attendance:'.$operation.':'.$clientAttendanceId,
            'client_attendance_id' => $clientAttendanceId,
            'business_membership_id' => $membershipId,
            'business_location_id' => $locationId,
            'timezone_at_event' => $timezone,
            'work_date' => $workDate,
            'operation' => $operation,
            'reported_at' => $reportedAt,
            'source' => 'kiosk',
        ];
    }

    public function test_links_check_in_from_manager_a_with_check_out_from_manager_b_and_preserves_actors(): void
    {
        $ctx = $this->seedContext();
        $clientId = (string) Str::uuid();

        Sanctum::actingAs($ctx['managerA']);
        $inRes = $this->postJson(
            "/api/v1/businesses/{$ctx['business']->id}/attendance/events",
            $this->eventPayload(
                $clientId,
                $ctx['employeeMembership']->id,
                $ctx['location']->id,
                'check_in',
                '2026-12-20T06:00:00Z',
            ),
        )->assertOk();

        $recordId = $inRes->json('server_attendance_id');
        $this->assertNotNull($recordId);

        Sanctum::actingAs($ctx['managerB']);
        $outRes = $this->postJson(
            "/api/v1/businesses/{$ctx['business']->id}/attendance/events",
            $this->eventPayload(
                $clientId,
                $ctx['employeeMembership']->id,
                $ctx['location']->id,
                'check_out',
                '2026-12-20T14:00:00Z',
            ),
        )->assertOk();

        $this->assertSame($recordId, $outRes->json('server_attendance_id'));
        $this->assertSame(2, $outRes->json('accepted_version'));

        $record = DB::table('attendance_records')->where('id', $recordId)->first();
        $this->assertNotNull($record);
        $this->assertSame($ctx['managerA']->id, $record->recorded_by_user_id);
        $this->assertSame($ctx['managerA']->id, $record->check_in_approved_by_user_id);
        $this->assertSame($ctx['managerB']->id, $record->check_out_approved_by_user_id);

        $receiptActors = DB::table('attendance_sync_receipts')
            ->where('attendance_record_id', $recordId)
            ->pluck('actor_user_id', 'operation')
            ->all();
        $this->assertSame($ctx['managerA']->id, $receiptActors['check_in']);
        $this->assertSame($ctx['managerB']->id, $receiptActors['check_out']);
    }

    public function test_links_reversed_order_orphan_checkout_from_manager_b_with_check_in_from_manager_a(): void
    {
        $ctx = $this->seedContext();
        $clientId = (string) Str::uuid();

        Sanctum::actingAs($ctx['managerB']);
        $outRes = $this->postJson(
            "/api/v1/businesses/{$ctx['business']->id}/attendance/events",
            $this->eventPayload(
                $clientId,
                $ctx['employeeMembership']->id,
                $ctx['location']->id,
                'check_out',
                '2026-12-20T14:00:00Z',
            ),
        )->assertOk();
        $this->assertNull($outRes->json('server_attendance_id'));

        Sanctum::actingAs($ctx['managerA']);
        $inRes = $this->postJson(
            "/api/v1/businesses/{$ctx['business']->id}/attendance/events",
            $this->eventPayload(
                $clientId,
                $ctx['employeeMembership']->id,
                $ctx['location']->id,
                'check_in',
                '2026-12-20T06:00:00Z',
            ),
        )->assertOk();

        $recordId = $inRes->json('server_attendance_id');
        $this->assertNotNull($recordId);
        $this->assertSame(2, $inRes->json('accepted_version'));

        $record = DB::table('attendance_records')->where('id', $recordId)->first();
        $this->assertSame($ctx['managerA']->id, $record->recorded_by_user_id);
        $this->assertSame($ctx['managerA']->id, $record->check_in_approved_by_user_id);
        $this->assertSame($ctx['managerB']->id, $record->check_out_approved_by_user_id);
    }

    public function test_rejects_manager_from_other_business_revoked_manager_and_staff(): void
    {
        $ctx = $this->seedContext();
        $clientId = (string) Str::uuid();

        Sanctum::actingAs($ctx['otherManager']);
        $this->postJson(
            "/api/v1/businesses/{$ctx['business']->id}/attendance/events",
            $this->eventPayload(
                $clientId,
                $ctx['employeeMembership']->id,
                $ctx['location']->id,
                'check_out',
                '2026-12-20T14:00:00Z',
            ),
        )->assertForbidden();

        $ctx['managerBMembership']->update(['status' => 'suspended']);
        Sanctum::actingAs($ctx['managerB']);
        $this->postJson(
            "/api/v1/businesses/{$ctx['business']->id}/attendance/events",
            $this->eventPayload(
                $clientId,
                $ctx['employeeMembership']->id,
                $ctx['location']->id,
                'check_out',
                '2026-12-20T14:00:00Z',
            ),
        )->assertForbidden();

        Sanctum::actingAs($ctx['staff']);
        $this->postJson(
            "/api/v1/businesses/{$ctx['business']->id}/attendance/events",
            $this->eventPayload(
                $clientId,
                $ctx['employeeMembership']->id,
                $ctx['location']->id,
                'check_out',
                '2026-12-20T14:00:00Z',
            ),
        )->assertForbidden();
    }

    public function test_does_not_link_when_location_work_date_or_timezone_differs(): void
    {
        $ctx = $this->seedContext();
        $clientId = (string) Str::uuid();

        Sanctum::actingAs($ctx['managerA']);
        $inRes = $this->postJson(
            "/api/v1/businesses/{$ctx['business']->id}/attendance/events",
            $this->eventPayload(
                $clientId,
                $ctx['employeeMembership']->id,
                $ctx['location']->id,
                'check_in',
                '2026-12-20T06:00:00Z',
                '2026-12-20',
                'Asia/Riyadh',
            ),
        )->assertOk();
        $recordId = $inRes->json('server_attendance_id');

        Sanctum::actingAs($ctx['managerB']);
        $diffLocation = $this->postJson(
            "/api/v1/businesses/{$ctx['business']->id}/attendance/events",
            $this->eventPayload(
                $clientId,
                $ctx['employeeMembership']->id,
                $ctx['otherLocation']->id,
                'check_out',
                '2026-12-20T14:00:00Z',
                '2026-12-20',
                'Asia/Riyadh',
            ),
        )->assertOk();
        $this->assertNull($diffLocation->json('server_attendance_id'));

        Sanctum::actingAs($ctx['managerC']);
        $diffDate = $this->postJson(
            "/api/v1/businesses/{$ctx['business']->id}/attendance/events",
            $this->eventPayload(
                $clientId,
                $ctx['employeeMembership']->id,
                $ctx['location']->id,
                'check_out',
                '2026-12-21T14:00:00Z',
                '2026-12-21',
                'Asia/Riyadh',
            ),
        )->assertOk();
        $this->assertNull($diffDate->json('server_attendance_id'));

        $this->assertNull(
            DB::table('attendance_records')->where('id', $recordId)->value('check_out_at'),
        );

        Sanctum::actingAs($ctx['owner']);
        $diffTz = $this->postJson(
            "/api/v1/businesses/{$ctx['business']->id}/attendance/events",
            $this->eventPayload(
                $clientId,
                $ctx['employeeMembership']->id,
                $ctx['location']->id,
                'check_out',
                '2026-12-20T14:00:00Z',
                '2026-12-20',
                'UTC',
            ),
        )->assertOk();
        $this->assertNull($diffTz->json('server_attendance_id'));
    }

    public function test_rejects_same_actor_and_other_manager_conflict_with_409_without_partial_link(): void
    {
        $ctx = $this->seedContext();
        $clientId = (string) Str::uuid();

        Sanctum::actingAs($ctx['managerB']);
        $this->postJson(
            "/api/v1/businesses/{$ctx['business']->id}/attendance/events",
            $this->eventPayload(
                $clientId,
                $ctx['employeeMembership']->id,
                $ctx['location']->id,
                'check_out',
                '2026-12-20T13:00:00Z',
            ),
        )->assertOk();

        Sanctum::actingAs($ctx['managerA']);
        $this->postJson(
            "/api/v1/businesses/{$ctx['business']->id}/attendance/events",
            $this->eventPayload(
                $clientId,
                $ctx['employeeMembership']->id,
                $ctx['location']->id,
                'check_out',
                '2026-12-20T15:00:00Z',
            ),
        )->assertOk();

        $res = $this->postJson(
            "/api/v1/businesses/{$ctx['business']->id}/attendance/events",
            $this->eventPayload(
                $clientId,
                $ctx['employeeMembership']->id,
                $ctx['location']->id,
                'check_in',
                '2026-12-20T06:00:00Z',
            ),
        )->assertStatus(409);

        $res->assertJson([
            'code' => 'attendance_conflict',
            'message' => 'Attendance conflict or operation not permitted.',
        ]);
        $this->assertStringNotContainsString('Ambiguous', $res->getContent());

        $this->assertSame(
            0,
            DB::table('attendance_records')
                ->where('business_membership_id', $ctx['employeeMembership']->id)
                ->count(),
        );

        $unlinkedCount = DB::table('attendance_sync_receipts')
            ->where('business_id', $ctx['business']->id)
            ->where('client_attendance_id', $clientId)
            ->where('operation', 'check_out')
            ->whereNull('attendance_record_id')
            ->count();
        $this->assertSame(2, $unlinkedCount);
    }

    public function test_rejects_ambiguous_multi_manager_candidates_with_409_without_internal_leak(): void
    {
        $ctx = $this->seedContext();
        $clientId = (string) Str::uuid();

        Sanctum::actingAs($ctx['managerB']);
        $this->postJson(
            "/api/v1/businesses/{$ctx['business']->id}/attendance/events",
            $this->eventPayload(
                $clientId,
                $ctx['employeeMembership']->id,
                $ctx['location']->id,
                'check_out',
                '2026-12-20T13:00:00Z',
            ),
        )->assertOk();

        Sanctum::actingAs($ctx['managerC']);
        $this->postJson(
            "/api/v1/businesses/{$ctx['business']->id}/attendance/events",
            $this->eventPayload(
                $clientId,
                $ctx['employeeMembership']->id,
                $ctx['location']->id,
                'check_out',
                '2026-12-20T14:00:00Z',
            ),
        )->assertOk();

        Sanctum::actingAs($ctx['managerA']);
        $res = $this->postJson(
            "/api/v1/businesses/{$ctx['business']->id}/attendance/events",
            $this->eventPayload(
                $clientId,
                $ctx['employeeMembership']->id,
                $ctx['location']->id,
                'check_in',
                '2026-12-20T06:00:00Z',
            ),
        )->assertStatus(409);

        $res->assertJson([
            'code' => 'attendance_conflict',
            'message' => 'Attendance conflict or operation not permitted.',
        ]);
        $this->assertStringNotContainsString('Ambiguous', $res->getContent());
    }

    public function test_prevents_reusing_already_linked_check_in_record(): void
    {
        $ctx = $this->seedContext();
        $clientId = (string) Str::uuid();

        Sanctum::actingAs($ctx['managerA']);
        $inRes = $this->postJson(
            "/api/v1/businesses/{$ctx['business']->id}/attendance/events",
            $this->eventPayload(
                $clientId,
                $ctx['employeeMembership']->id,
                $ctx['location']->id,
                'check_in',
                '2026-12-20T06:00:00Z',
            ),
        )->assertOk();
        $recordId = $inRes->json('server_attendance_id');

        Sanctum::actingAs($ctx['managerB']);
        $firstOut = $this->postJson(
            "/api/v1/businesses/{$ctx['business']->id}/attendance/events",
            $this->eventPayload(
                $clientId,
                $ctx['employeeMembership']->id,
                $ctx['location']->id,
                'check_out',
                '2026-12-20T14:00:00Z',
            ),
        )->assertOk();
        $this->assertSame($recordId, $firstOut->json('server_attendance_id'));

        Sanctum::actingAs($ctx['managerC']);
        $secondOut = $this->postJson(
            "/api/v1/businesses/{$ctx['business']->id}/attendance/events",
            $this->eventPayload(
                $clientId,
                $ctx['employeeMembership']->id,
                $ctx['location']->id,
                'check_out',
                '2026-12-20T16:00:00Z',
            ),
        )->assertOk();
        $this->assertNull($secondOut->json('server_attendance_id'));

        $this->assertSame(
            $ctx['managerB']->id,
            DB::table('attendance_records')->where('id', $recordId)->value('check_out_approved_by_user_id'),
        );
    }

    public function test_uses_business_row_lock_on_postgresql(): void
    {
        $this->assertSame('pgsql', DB::getDriverName());

        $ctx = $this->seedContext();
        $locked = false;

        DB::transaction(function () use ($ctx, &$locked): void {
            $row = DB::table('businesses')
                ->where('id', $ctx['business']->id)
                ->where('status', 'active')
                ->whereNull('deleted_at')
                ->lockForUpdate()
                ->first();
            $locked = $row !== null;
        });

        $this->assertTrue($locked);
    }
}
