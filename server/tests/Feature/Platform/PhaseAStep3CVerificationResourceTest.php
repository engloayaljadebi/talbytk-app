<?php

declare(strict_types=1);

namespace Tests\Feature\Platform;

use App\Filament\Resources\Verifications\Pages\ManageVerifications;
use App\Filament\Resources\Verifications\VerificationResource;
use App\Models\Business;
use App\Models\PlatformPermissionGrant;
use App\Models\PlatformRoleAssignment;
use App\Models\User;
use App\Models\Verification;
use App\Models\VerificationEvent;
use Database\Seeders\BusinessCapabilitySeeder;
use Database\Seeders\BusinessRoleSeeder;
use Database\Seeders\PlatformRbacSeeder;
use Filament\Actions\Exceptions\ActionNotResolvableException;
use Filament\Facades\Filament;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Livewire\Livewire;
use Tests\TestCase;

final class PhaseAStep3CVerificationResourceTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        $this->seed([
            BusinessRoleSeeder::class,
            BusinessCapabilitySeeder::class,
            PlatformRbacSeeder::class,
        ]);

        Filament::setCurrentPanel(Filament::getPanel('admin'));
    }

    public function test_supplier_reviewer_only_sees_and_reviews_supplier_requests(): void
    {
        $owner = User::factory()->create(['status' => 'active']);
        $business = $this->makeBusinessWithOwner($owner);
        $supplierReviewer = $this->makeUserWithGrants(['access_platform_panel', 'review_supplier_approvals']);

        $supplierVerification = $this->makeVerification($business, $owner, 'supplier_approval', 'pending');
        $shopVerification = $this->makeVerification($business, $owner, 'shop_approval', 'pending');

        $this->actingAs($supplierReviewer, 'web');

        $this->assertTrue(VerificationResource::canView($supplierVerification));
        $this->assertFalse(VerificationResource::canView($shopVerification));

        $component = Livewire::test(ManageVerifications::class)
            ->assertCanSeeTableRecords([$supplierVerification])
            ->assertCanNotSeeTableRecords([$shopVerification])
            ->assertTableActionVisible('approve', $supplierVerification)
            ->assertTableActionVisible('requestInfo', $supplierVerification);

        // Direct action call against the out-of-scope shop verification must be rejected.
        $this->assertThrows(
            fn () => $component->callTableAction('approve', $shopVerification, data: ['review_note' => 'Nope']),
            ActionNotResolvableException::class,
        );
    }

    public function test_shop_reviewer_only_sees_and_reviews_shop_requests(): void
    {
        $owner = User::factory()->create(['status' => 'active']);
        $business = $this->makeBusinessWithOwner($owner);
        $shopReviewer = $this->makeUserWithGrants(['access_platform_panel', 'review_shop_approvals']);

        $supplierVerification = $this->makeVerification($business, $owner, 'supplier_approval', 'pending');
        $shopVerification = $this->makeVerification($business, $owner, 'shop_approval', 'pending');

        $this->actingAs($shopReviewer, 'web');

        $this->assertFalse(VerificationResource::canView($supplierVerification));
        $this->assertTrue(VerificationResource::canView($shopVerification));

        $component = Livewire::test(ManageVerifications::class)
            ->assertCanSeeTableRecords([$shopVerification])
            ->assertCanNotSeeTableRecords([$supplierVerification])
            ->assertTableActionVisible('approve', $shopVerification);

        $this->assertThrows(
            fn () => $component->callTableAction('approve', $supplierVerification, data: ['review_note' => 'Nope']),
            ActionNotResolvableException::class,
        );
    }

    public function test_view_only_supervisor_can_see_requests_but_cannot_execute_actions(): void
    {
        $owner = User::factory()->create(['status' => 'active']);
        $business = $this->makeBusinessWithOwner($owner);
        $supervisor = User::factory()->create(['status' => 'active']);

        PlatformRoleAssignment::query()->create([
            'user_id' => $supervisor->id,
            'role_code' => 'platform_supervisor',
            'granted_at' => now(),
        ]);

        $verification = $this->makeVerification($business, $owner, 'supplier_approval', 'pending');

        $this->actingAs($supervisor, 'web');

        Livewire::test(ManageVerifications::class)
            ->assertCanSeeTableRecords([$verification])
            ->assertTableActionHidden('approve', $verification)
            ->assertTableActionHidden('requestInfo', $verification)
            ->assertTableActionHidden('reject', $verification)
            ->assertTableActionHidden('revoke', $verification);
    }

    public function test_unauthorized_user_cannot_access_verifications_panel(): void
    {
        $regular = User::factory()->create(['status' => 'active']);

        $this->actingAs($regular, 'web')
            ->get('/admin/verifications')
            ->assertForbidden();
    }

    public function test_request_info_and_revoke_actions_work_and_record_events(): void
    {
        $owner = User::factory()->create(['status' => 'active']);
        $business = $this->makeBusinessWithOwner($owner);
        $admin = User::factory()->create(['status' => 'active']);

        PlatformRoleAssignment::query()->create([
            'user_id' => $admin->id,
            'role_code' => 'platform_admin',
            'granted_at' => now(),
        ]);

        $pending = $this->makeVerification($business, $owner, 'supplier_approval', 'pending');

        $this->actingAs($admin, 'web');

        Livewire::test(ManageVerifications::class)
            ->callTableAction('requestInfo', $pending, data: [
                'review_note' => 'Please attach valid license',
            ])
            ->assertHasNoTableActionErrors();

        $this->assertSame('requires_info', $pending->refresh()->status);
        $this->assertDatabaseHas('verification_events', [
            'verification_id' => $pending->id,
            'from_status' => 'pending',
            'to_status' => 'requires_info',
            'note' => 'Please attach valid license',
        ]);

        // Approve a fresh pending shop verification, then revoke it via Filament action.
        $shop = $this->makeVerification($business, $owner, 'shop_approval', 'pending');

        Livewire::test(ManageVerifications::class)
            ->assertTableActionHidden('revoke', $shop)
            ->callTableAction('approve', $shop, data: ['review_note' => 'Approved shop'])
            ->assertHasNoTableActionErrors();

        $this->assertSame('approved', $shop->refresh()->status);

        Livewire::test(ManageVerifications::class)
            ->assertTableActionVisible('revoke', $shop)
            ->callTableAction('revoke', $shop, data: ['review_note' => 'Policy violation'])
            ->assertHasNoTableActionErrors();

        $this->assertSame('revoked', $shop->refresh()->status);
        $this->assertNotNull($shop->revoked_at);
        $this->assertSame(
            ['approved', 'revoked'],
            VerificationEvent::query()
                ->where('verification_id', $shop->id)
                ->orderBy('created_at')
                ->pluck('to_status')
                ->all(),
        );
    }

    /** @param list<string> $permissions */
    private function makeUserWithGrants(array $permissions): User
    {
        $granter = User::factory()->create(['status' => 'active']);
        $user = User::factory()->create(['status' => 'active']);

        foreach ($permissions as $permission) {
            PlatformPermissionGrant::query()->create([
                'user_id' => $user->id,
                'permission_code' => $permission,
                'granted_by_user_id' => $granter->id,
                'granted_at' => now(),
            ]);
        }

        return $user;
    }

    private function makeBusinessWithOwner(User $owner): Business
    {
        $business = Business::query()->create([
            'name' => 'Stage 3C Business',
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

    private function makeVerification(Business $business, User $owner, string $type, string $status): Verification
    {
        return Verification::query()->create([
            'verification_type_code' => $type,
            'business_id' => $business->id,
            'requested_by_user_id' => $owner->id,
            'status' => $status,
            'requested_at' => now(),
            'reviewed_at' => $status === 'pending' ? null : now(),
        ]);
    }
}
