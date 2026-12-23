<?php

declare(strict_types=1);

namespace Tests\Feature\Platform;

use App\Models\AuditLog;
use App\Models\Business;
use App\Models\PlatformRoleAssignment;
use App\Models\User;
use App\Services\Platform\AdminBusinessManagementService;
use App\Support\Platform\PlatformActionContext;
use Database\Seeders\BusinessRoleSeeder;
use Database\Seeders\PlatformRbacSeeder;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Database\Eloquent\ModelNotFoundException;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Log;
use Illuminate\Validation\ValidationException;
use Tests\TestCase;

final class PhaseD1AdminBusinessServiceTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        $this->seed([
            BusinessRoleSeeder::class,
            PlatformRbacSeeder::class,
        ]);
    }

    public function test_admin_can_manage_business_on_behalf_without_forging_membership(): void
    {
        $admin = $this->makeRoleUser('platform_admin');
        $owner = User::factory()->create(['status' => 'active']);
        $business = $this->makeBusinessWithOwner($owner);

        $service = app(AdminBusinessManagementService::class);
        $ctx = new PlatformActionContext($admin, 'manage_businesses', $business->id, 'Support update');

        $updated = $service->updateBusiness($ctx, $business, [
            'name' => 'Updated Name',
            'legal_name' => 'Updated Legal Co',
            'description' => 'Updated description',
        ]);

        $this->assertSame('Updated Name', $updated->name);
        $this->assertDatabaseMissing('business_memberships', [
            'business_id' => $business->id,
            'user_id' => $admin->id,
        ]);

        $audit = AuditLog::query()
            ->where('action', 'business.updated')
            ->where('acting_on_behalf_of_business_id', $business->id)
            ->first();

        $this->assertNotNull($audit);
        $this->assertSame($admin->id, $audit->actor_user_id);
        $this->assertSame('succeeded', $audit->outcome);

        $suspended = $service->setBusinessStatus(
            new PlatformActionContext($admin, 'manage_businesses', $business->id, 'Temporary review'),
            $updated,
            'suspended',
        );
        $this->assertSame('suspended', $suspended->status);
    }

    public function test_mismatched_context_business_and_ability_are_rejected(): void
    {
        $admin = $this->makeRoleUser('platform_admin');
        $owner = User::factory()->create(['status' => 'active']);
        $businessA = $this->makeBusinessWithOwner($owner);
        $businessB = $this->makeBusinessWithOwner($owner);
        $service = app(AdminBusinessManagementService::class);

        $wrongBusinessCtx = new PlatformActionContext($admin, 'manage_businesses', $businessA->id, 'Mismatch');
        $this->assertThrows(
            fn () => $service->updateBusiness($wrongBusinessCtx, $businessB, ['name' => 'Should Fail']),
            AuthorizationException::class,
        );

        $wrongAbilityCtx = new PlatformActionContext($admin, 'view_businesses', $businessA->id, 'Mismatch');
        $this->assertThrows(
            fn () => $service->updateBusiness($wrongAbilityCtx, $businessA, ['name' => 'Should Fail']),
            AuthorizationException::class,
        );

        $this->assertNotSame('Should Fail', $businessA->refresh()->name);
        $this->assertNotSame('Should Fail', $businessB->refresh()->name);
    }

    public function test_last_active_owner_cannot_be_removed_or_suspended_and_two_owners_allow_one_removal(): void
    {
        $admin = $this->makeRoleUser('platform_admin');
        $owner1 = User::factory()->create(['status' => 'active']);
        $owner2 = User::factory()->create(['status' => 'active']);
        $business = $this->makeBusinessWithOwner($owner1);
        $m1 = $business->memberships()->firstOrFail();

        $service = app(AdminBusinessManagementService::class);
        $ctx = new PlatformActionContext($admin, 'manage_business_memberships', $business->id, 'Owner check');

        // Cannot strip owner role or suspend the sole active owner.
        $this->assertThrows(
            fn () => $service->updateMembership($ctx, $business, $m1, 'active', ['manager']),
            ValidationException::class,
        );
        $this->assertThrows(
            fn () => $service->updateMembership($ctx, $business, $m1, 'suspended', ['owner']),
            ValidationException::class,
        );

        // Add a second active owner, then removing/demoting the first is allowed.
        $m2 = $business->memberships()->create([
            'user_id' => $owner2->id,
            'status' => 'active',
            'joined_at' => now(),
        ]);
        $m2->roles()->attach('owner', ['assigned_by_membership_id' => null, 'assigned_at' => now()]);

        $service->updateMembership($ctx, $business, $m1, 'active', ['manager']);
        $this->assertDatabaseHas('membership_roles', ['membership_id' => $m1->id, 'role_code' => 'manager']);

        // Now m2 is the sole active owner and cannot be removed.
        $this->assertThrows(
            fn () => $service->updateMembership($ctx, $business, $m2, 'left', ['owner']),
            ValidationException::class,
        );
    }

    public function test_primary_location_rules_and_cross_business_idor_are_enforced(): void
    {
        $admin = $this->makeRoleUser('platform_admin');
        $owner = User::factory()->create(['status' => 'active']);
        $businessA = $this->makeBusinessWithOwner($owner);
        $businessB = $this->makeBusinessWithOwner($owner);

        $service = app(AdminBusinessManagementService::class);
        $ctxA = new PlatformActionContext($admin, 'manage_business_locations', $businessA->id, 'Loc test');

        $activeLoc = $service->createLocation($ctxA, $businessA, [
            'name' => 'Active Branch',
            'type' => 'branch',
            'timezone' => 'Asia/Aden',
            'country_code' => 'YE',
        ]);
        $inactiveLoc = $service->createLocation($ctxA, $businessA, [
            'name' => 'Closed Branch',
            'type' => 'warehouse',
            'timezone' => 'Asia/Aden',
            'country_code' => 'YE',
            'status' => 'temporarily_closed',
        ]);

        // Cannot set non-active location as primary.
        $this->assertThrows(
            fn () => $service->setPrimaryLocation($ctxA, $businessA, $inactiveLoc),
            ValidationException::class,
        );

        // Set active as primary, then verify it cannot be deactivated directly.
        $service->setPrimaryLocation($ctxA, $businessA, $activeLoc);
        $this->assertTrue((bool) $activeLoc->refresh()->is_primary);

        $this->assertThrows(
            fn () => $service->updateLocation($ctxA, $businessA, $activeLoc, ['status' => 'closed']),
            ValidationException::class,
        );

        // Cross-business IDOR: cannot update businessA's location under businessB.
        $ctxB = new PlatformActionContext($admin, 'manage_business_locations', $businessB->id, 'IDOR attempt');
        $this->assertThrows(
            fn () => $service->updateLocation($ctxB, $businessB, $activeLoc, ['name' => 'Hijacked']),
            ModelNotFoundException::class,
        );
    }

    public function test_failed_mutation_rolls_back_business_and_attempts_failed_audit(): void
    {
        Log::spy();

        $admin = $this->makeRoleUser('platform_admin');
        $owner = User::factory()->create(['status' => 'active']);
        $business = $this->makeBusinessWithOwner($owner);
        $service = app(AdminBusinessManagementService::class);
        $ctx = new PlatformActionContext($admin, 'manage_businesses', $business->id, 'Rollback check');

        $this->assertThrows(
            fn () => $service->updateBusiness($ctx, $business, ['name' => '']),
            ValidationException::class,
        );

        $this->assertSame('Original Business', $business->refresh()->name);
        $this->assertDatabaseMissing('audit_logs', [
            'action' => 'business.updated',
            'actor_user_id' => $admin->id,
            'acting_on_behalf_of_business_id' => $business->id,
            'outcome' => 'succeeded',
        ]);
        // Under RefreshDatabase's outer uncommitted transaction, pgsql_audit cannot
        // see the uncommitted FK target and therefore triggers audit_fallback.
        Log::shouldHaveReceived('error')
            ->once()
            ->withArgs(fn (string $message): bool => $message === 'audit_fallback');
    }

    public function test_contact_validation_rejects_invalid_phone_email_and_url(): void
    {
        $admin = $this->makeRoleUser('platform_admin');
        $owner = User::factory()->create(['status' => 'active']);
        $business = $this->makeBusinessWithOwner($owner);
        $service = app(AdminBusinessManagementService::class);
        $ctx = new PlatformActionContext($admin, 'manage_businesses', $business->id, 'Contact test');

        $this->assertThrows(
            fn () => $service->addContact($ctx, $business, ['type' => 'phone', 'value' => 'not-a-phone']),
            ValidationException::class,
        );
        $this->assertThrows(
            fn () => $service->addContact($ctx, $business, ['type' => 'email', 'value' => 'not-an-email']),
            ValidationException::class,
        );
        $this->assertThrows(
            fn () => $service->addContact($ctx, $business, ['type' => 'website', 'value' => 'javascript:alert(1)']),
            ValidationException::class,
        );

        $valid = $service->addContact($ctx, $business, ['type' => 'email', 'value' => 'INFO@Example.COM']);
        $this->assertSame('info@example.com', $valid->value);
    }

    public function test_suspended_or_unauthorized_admin_cannot_mutate_business(): void
    {
        $supervisor = $this->makeRoleUser('platform_supervisor');
        $suspendedAdmin = $this->makeRoleUser('platform_admin');
        $suspendedAdmin->update(['status' => 'suspended']);
        $owner = User::factory()->create(['status' => 'active']);
        $business = $this->makeBusinessWithOwner($owner);
        $service = app(AdminBusinessManagementService::class);

        $this->assertThrows(
            fn () => $service->updateBusiness(
                new PlatformActionContext($supervisor, 'manage_businesses', $business->id, 'Attempt'),
                $business,
                ['name' => 'No Perm'],
            ),
            AuthorizationException::class,
        );

        $this->assertThrows(
            fn () => $service->updateBusiness(
                new PlatformActionContext($suspendedAdmin, 'manage_businesses', $business->id, 'Attempt'),
                $business,
                ['name' => 'Suspended'],
            ),
            AuthorizationException::class,
        );

        $this->assertSame('Original Business', $business->refresh()->name);
    }

    private function makeRoleUser(string $roleCode): User
    {
        $user = User::factory()->create(['status' => 'active']);

        PlatformRoleAssignment::query()->create([
            'user_id' => $user->id,
            'role_code' => $roleCode,
            'granted_at' => now()->subMinute(),
        ]);

        return $user;
    }

    private function makeBusinessWithOwner(User $owner): Business
    {
        $business = Business::query()->create([
            'name' => 'Original Business',
            'status' => 'active',
        ]);

        $membership = $business->memberships()->create([
            'user_id' => $owner->id,
            'status' => 'active',
            'joined_at' => now(),
        ]);

        $membership->roles()->attach('owner', [
            'assigned_by_membership_id' => null,
            'assigned_at' => now(),
        ]);

        return $business;
    }
}
