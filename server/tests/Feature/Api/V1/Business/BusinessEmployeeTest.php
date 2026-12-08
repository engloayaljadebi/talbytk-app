<?php

declare(strict_types=1);

namespace Tests\Feature\Api\V1\Business;

use App\Models\Business;
use App\Models\User;
use Database\Seeders\BusinessRoleSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

final class BusinessEmployeeTest extends TestCase
{
    use RefreshDatabase;

    private function seedBusiness(): array
    {
        $this->seed(BusinessRoleSeeder::class);

        $business = Business::create(['name' => 'متجر الاختبار', 'status' => 'active']);
        $business->locations()->create([
            'name' => 'الفرع الرئيسي',
            'type' => 'branch',
            'is_primary' => true,
            'status' => 'active',
            'timezone' => 'Asia/Aden',
            'country_code' => 'YE',
        ]);

        $owner = User::factory()->create(['status' => 'active']);
        $manager = User::factory()->create(['status' => 'active']);
        $staff = User::factory()->create(['status' => 'active']);
        $outsider = User::factory()->create(['status' => 'active']);

        $ownerMem = $business->memberships()->create(['user_id' => $owner->id, 'status' => 'active']);
        $mgrMem = $business->memberships()->create(['user_id' => $manager->id, 'status' => 'active']);
        $staffMem = $business->memberships()->create(['user_id' => $staff->id, 'status' => 'active']);

        DB::table('membership_roles')->insert([
            ['membership_id' => $ownerMem->id, 'role_code' => 'owner', 'assigned_at' => now()],
            ['membership_id' => $mgrMem->id, 'role_code' => 'manager', 'assigned_at' => now()],
            ['membership_id' => $staffMem->id, 'role_code' => 'staff', 'assigned_at' => now()],
        ]);

        return compact('business', 'owner', 'manager', 'staff', 'outsider');
    }

    public function test_owner_can_create_staff_and_manager_without_duplicating_tables(): void
    {
        $ctx = $this->seedBusiness();
        config(['attendance_read.api_enabled' => true]);

        Sanctum::actingAs($ctx['owner']);

        $response = $this->postJson("/api/v1/businesses/{$ctx['business']->id}/employees", [
            'display_name' => 'أحمد الموظف',
            'username' => 'ahmademp1',
            'password' => 'StrongPass123',
            'role_code' => 'staff',
        ]);

        $response->assertCreated()
            ->assertJsonPath('data.username', 'ahmademp1')
            ->assertJsonPath('data.display_name', 'أحمد الموظف')
            ->assertJsonPath('data.business_id', $ctx['business']->id)
            ->assertJsonPath('data.role_code', 'staff');

        $membershipId = $response->json('data.business_membership_id');

        $snapshot = $this->get(
            "/api/v1/businesses/{$ctx['business']->id}/attendance/snapshot",
            ['Accept' => 'application/json'],
        );
        $snapshot->assertOk();
        $ids = collect($snapshot->json('memberships'))->pluck('business_membership_id')->all();
        $this->assertContains($membershipId, $ids);

        // Manager role allowed for owner
        $mgrRes = $this->postJson("/api/v1/businesses/{$ctx['business']->id}/employees", [
            'display_name' => 'سالم المدير',
            'username' => 'salemmgr1',
            'password' => 'StrongPass123',
            'role_code' => 'manager',
        ]);
        $mgrRes->assertCreated()->assertJsonPath('data.role_code', 'manager');

        // Created employee can authenticate directly via /auth/login
        $this->postJson('/api/v1/auth/login', [
            'login' => 'ahmademp1',
            'password' => 'StrongPass123',
            'device_name' => 'test-device',
        ])->assertOk();
    }

    public function test_manager_can_create_staff_but_cannot_create_manager(): void
    {
        $ctx = $this->seedBusiness();
        Sanctum::actingAs($ctx['manager']);

        $this->postJson("/api/v1/businesses/{$ctx['business']->id}/employees", [
            'display_name' => 'موظف جديد',
            'username' => 'staffbymgr',
            'password' => 'StrongPass123',
            'role_code' => 'staff',
        ])->assertCreated();

        $this->postJson("/api/v1/businesses/{$ctx['business']->id}/employees", [
            'display_name' => 'مدير مرفوض',
            'username' => 'mgrbymgr',
            'password' => 'StrongPass123',
            'role_code' => 'manager',
        ])->assertForbidden();
    }

    public function test_staff_outsider_and_duplicate_username_are_rejected(): void
    {
        $ctx = $this->seedBusiness();

        Sanctum::actingAs($ctx['staff']);
        $this->postJson("/api/v1/businesses/{$ctx['business']->id}/employees", [
            'display_name' => 'محاولة موظف',
            'username' => 'empdenied1',
            'password' => 'StrongPass123',
            'role_code' => 'staff',
        ])->assertForbidden();

        Sanctum::actingAs($ctx['outsider']);
        $this->postJson("/api/v1/businesses/{$ctx['business']->id}/employees", [
            'display_name' => 'دخيل',
            'username' => 'empoutsider1',
            'password' => 'StrongPass123',
            'role_code' => 'staff',
        ])->assertNotFound();

        Sanctum::actingAs($ctx['owner']);
        $this->postJson("/api/v1/businesses/{$ctx['business']->id}/employees", [
            'display_name' => 'مكرر',
            'username' => strtoupper($ctx['staff']->username),
            'password' => 'StrongPass123',
            'role_code' => 'staff',
        ])->assertUnprocessable()->assertJsonValidationErrors(['username']);
    }
}
