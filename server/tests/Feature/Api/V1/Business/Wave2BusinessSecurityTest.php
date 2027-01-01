<?php

declare(strict_types=1);

namespace Tests\Feature\Api\V1\Business;

use App\Models\Business;
use App\Models\BusinessMembership;
use App\Models\BusinessRole;
use App\Models\PlatformRoleAssignment;
use App\Models\User;
use App\Services\Business\BusinessAccessService;
use App\Services\Business\BusinessEmployeeService;
use App\Services\Business\BusinessUpdateService;
use App\Services\Platform\AdminBusinessManagementService;
use App\Support\Platform\PlatformActionContext;
use Database\Seeders\BusinessRoleSeeder;
use Database\Seeders\PlatformRbacSeeder;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Validation\ValidationException;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

final class Wave2BusinessSecurityTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        $this->seed(BusinessRoleSeeder::class);
        $this->seed(PlatformRbacSeeder::class);
    }

    public function test_employee_service_blocks_creating_owner_role(): void
    {
        [$owner, $business] = $this->createBusinessWithOwner();

        $service = app(BusinessEmployeeService::class);

        $this->expectException(AuthorizationException::class);

        $service->create($owner, $business->id, [
            'display_name' => 'Fake Owner',
            'username' => 'fakeowner99',
            'password' => 'StrongPass123!',
            'role_code' => 'owner',
        ]);
    }

    public function test_api_blocks_creating_owner_role_directly(): void
    {
        [$owner, $business] = $this->createBusinessWithOwner();
        Sanctum::actingAs($owner);

        $response = $this->postJson("/api/v1/businesses/{$business->id}/employees", [
            'display_name' => 'Fake Owner',
            'username' => 'fakeownerapi1',
            'password' => 'StrongPass123!',
            'role_code' => 'owner',
        ]);

        $response->assertStatus(422);
        $this->assertDatabaseMissing('users', ['username' => 'fakeownerapi1']);
    }

    public function test_inactive_business_blocks_employee_creation_and_business_update(): void
    {
        [$owner, $business] = $this->createBusinessWithOwner();
        $business->update(['status' => 'suspended']);

        $employeeService = app(BusinessEmployeeService::class);
        $updateService = app(BusinessUpdateService::class);

        try {
            $employeeService->create($owner, $business->id, [
                'display_name' => 'New Staff',
                'username' => 'newstaff99',
                'password' => 'StrongPass123!',
                'role_code' => 'staff',
            ]);
            $this->fail('Expected AuthorizationException for inactive business employee creation.');
        } catch (AuthorizationException) {
            $this->assertDatabaseMissing('users', ['username' => 'newstaff99']);
        }

        try {
            $updateService->update($owner, $business->id, ['name' => 'Hacked Name']);
            $this->fail('Expected AuthorizationException for inactive business update.');
        } catch (AuthorizationException) {
            $this->assertDatabaseHas('businesses', ['id' => $business->id, 'name' => 'Active Store']);
        }
    }

    public function test_disabled_or_soft_deleted_user_cannot_access_business_services(): void
    {
        [$owner, $business] = $this->createBusinessWithOwner();
        $accessService = app(BusinessAccessService::class);

        $owner->update(['status' => 'disabled']);
        try {
            $accessService->activeMembership($owner, $business->id);
            $this->fail('Expected AuthorizationException for disabled user.');
        } catch (AuthorizationException) {
            $this->assertTrue(true);
        }

        $owner->update(['status' => 'active']);
        $owner->delete();
        try {
            $accessService->ensureCanUpdate($owner, $business->id);
            $this->fail('Expected AuthorizationException for soft-deleted user.');
        } catch (AuthorizationException) {
            $this->assertTrue(true);
        }
    }

    public function test_admin_cannot_grant_ownership_to_suspended_or_deleted_user(): void
    {
        $admin = $this->createPlatformSuperAdmin();
        [, $business] = $this->createBusinessWithOwner();
        $service = app(AdminBusinessManagementService::class);
        $context = new PlatformActionContext($admin, 'manage_business_memberships', $business->id, 'Transfer test');

        $suspendedUser = User::factory()->create(['status' => 'suspended']);
        $suspendedMembership = $this->attachMembership($business, $suspendedUser, 'staff');

        try {
            $service->updateMembership($context, $business, $suspendedMembership, 'active', ['owner']);
            $this->fail('Expected ValidationException when granting ownership to suspended user.');
        } catch (ValidationException) {
            $this->assertTrue(true);
        }

        $deletedUser = User::factory()->create(['status' => 'active']);
        $deletedMembership = $this->attachMembership($business, $deletedUser, 'staff');
        $deletedUser->delete();

        $this->expectException(ValidationException::class);
        $service->updateMembership($context, $business, $deletedMembership, 'active', ['owner']);
    }

    public function test_admin_cannot_disable_last_active_owner_when_other_owner_is_inactive_or_deleted(): void
    {
        $admin = $this->createPlatformSuperAdmin();
        [, $business, $activeOwnerMembership] = $this->createBusinessWithOwner();
        $service = app(AdminBusinessManagementService::class);
        $context = new PlatformActionContext($admin, 'manage_business_memberships', $business->id, 'Demote owner test');

        $suspendedOwner = User::factory()->create(['status' => 'suspended']);
        $this->attachMembership($business, $suspendedOwner, 'owner');

        $deletedOwner = User::factory()->create(['status' => 'active']);
        $this->attachMembership($business, $deletedOwner, 'owner');
        $deletedOwner->delete();

        $this->expectException(ValidationException::class);
        $service->updateMembership($context, $business, $activeOwnerMembership, 'suspended', ['owner']);
    }

    public function test_inactive_business_role_is_excluded_from_update_response(): void
    {
        [$owner, $business, $membership] = $this->createBusinessWithOwner();

        BusinessRole::query()->firstOrCreate(
            ['code' => 'legacy_role'],
            ['name_ar' => 'دور قديم', 'is_active' => false],
        );
        $membership->roles()->attach('legacy_role', ['assigned_at' => now()]);

        $updated = app(BusinessUpdateService::class)->update($owner, $business->id, [
            'name' => 'Updated Store',
        ]);

        $loadedRoleCodes = $updated->memberships->first()->roles->pluck('code')->all();
        $this->assertSame(['owner'], $loadedRoleCodes);
    }

    /** @return array{0: User, 1: Business, 2: BusinessMembership} */
    private function createBusinessWithOwner(): array
    {
        $owner = User::factory()->create(['status' => 'active']);
        $business = Business::query()->create([
            'name' => 'Active Store',
            'status' => 'active',
        ]);
        $membership = $this->attachMembership($business, $owner, 'owner');

        return [$owner, $business, $membership];
    }

    private function attachMembership(Business $business, User $user, string $roleCode): BusinessMembership
    {
        $membership = BusinessMembership::query()->create([
            'business_id' => $business->id,
            'user_id' => $user->id,
            'status' => 'active',
            'joined_at' => now(),
            'left_at' => null,
        ]);
        $membership->roles()->attach($roleCode, ['assigned_at' => now()]);

        return $membership;
    }

    private function createPlatformSuperAdmin(): User
    {
        $admin = User::factory()->create(['status' => 'active']);
        PlatformRoleAssignment::query()->create([
            'user_id' => $admin->id,
            'role_code' => 'platform_super_admin',
            'granted_at' => now(),
        ]);

        return $admin;
    }
}
