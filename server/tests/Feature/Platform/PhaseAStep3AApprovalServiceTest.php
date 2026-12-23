<?php

declare(strict_types=1);

namespace Tests\Feature\Platform;

use App\Models\Business;
use App\Models\PlatformPermissionGrant;
use App\Models\PlatformRoleAssignment;
use App\Models\User;
use App\Models\Verification;
use App\Models\VerificationEvent;
use App\Services\Business\SupplierApprovalReviewService;
use Database\Seeders\BusinessCapabilitySeeder;
use Database\Seeders\BusinessRoleSeeder;
use Database\Seeders\PlatformRbacSeeder;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;
use Symfony\Component\HttpKernel\Exception\ConflictHttpException;
use Tests\TestCase;

final class PhaseAStep3AApprovalServiceTest extends TestCase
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
    }

    public function test_full_lifecycle_preserves_history_and_reactivates_disabled_capability(): void
    {
        $admin = $this->makeAdmin();
        $owner = User::factory()->create(['status' => 'active']);
        $business = $this->makeBusinessWithOwner($owner);

        $verification = Verification::query()->create([
            'verification_type_code' => 'supplier_approval',
            'business_id' => $business->id,
            'requested_by_user_id' => $owner->id,
            'status' => 'pending',
            'requested_at' => now()->subHours(2),
        ]);

        $service = app(SupplierApprovalReviewService::class);

        // pending -> requires_info (mandatory note)
        $this->assertThrows(
            fn () => $service->requestInfo($verification->id, $admin, '   '),
            ValidationException::class,
        );

        $infoRequested = $service->requestInfo($verification->id, $admin, 'Upload trade license');
        $this->assertSame('requires_info', $infoRequested->status);
        $this->assertDatabaseMissing('business_capability_assignments', [
            'business_id' => $business->id,
            'capability_code' => 'supplier',
        ]);

        // requires_info -> pending (owner resubmits)
        $resubmitted = $service->resubmit($verification->id, $owner, 'License uploaded');
        $this->assertSame('pending', $resubmitted->status);
        $this->assertNull($resubmitted->reviewed_at);

        // pending -> approved (activates capability)
        $approved = $service->approve($verification->id, $admin, 'Verified');
        $this->assertSame('approved', $approved->status);
        $this->assertDatabaseHas('business_capability_assignments', [
            'business_id' => $business->id,
            'capability_code' => 'supplier',
            'disabled_at' => null,
        ]);

        // approved -> revoked (disables capability, mandatory reason)
        $this->assertThrows(
            fn () => $service->revoke($verification->id, $admin, ''),
            ValidationException::class,
        );

        $revoked = $service->revoke($verification->id, $admin, 'Compliance breach');
        $this->assertSame('revoked', $revoked->status);
        $this->assertNotNull($revoked->revoked_at);

        $capAfterRevoke = DB::table('business_capability_assignments')
            ->where('business_id', $business->id)
            ->where('capability_code', 'supplier')
            ->first();
        $this->assertNotNull($capAfterRevoke->disabled_at);

        // Prior verification has full append-only history of 4 transitions.
        $this->assertSame(
            ['requires_info', 'pending', 'approved', 'revoked'],
            VerificationEvent::query()
                ->where('verification_id', $verification->id)
                ->orderBy('created_at')
                ->pluck('to_status')
                ->all(),
        );

        // New submission after revoke re-enables the existing capability row without duplicating it.
        $newVerification = Verification::query()->create([
            'verification_type_code' => 'supplier_approval',
            'business_id' => $business->id,
            'requested_by_user_id' => $owner->id,
            'status' => 'pending',
            'requested_at' => now(),
        ]);

        $reapproved = $service->approve($newVerification->id, $admin, 'Re-approved');
        $this->assertSame('approved', $reapproved->status);

        $this->assertSame(
            1,
            DB::table('business_capability_assignments')
                ->where('business_id', $business->id)
                ->where('capability_code', 'supplier')
                ->count(),
        );

        $this->assertDatabaseHas('business_capability_assignments', [
            'business_id' => $business->id,
            'capability_code' => 'supplier',
            'disabled_at' => null,
            'enabled_by_membership_id' => null,
        ]);

        $this->assertDatabaseHas('audit_logs', [
            'action' => 'verification.revoked',
            'outcome' => 'succeeded',
            'actor_user_id' => $admin->id,
            'acting_on_behalf_of_business_id' => $business->id,
        ]);
    }

    public function test_supplier_and_shop_review_permissions_are_strictly_separated(): void
    {
        $owner = User::factory()->create(['status' => 'active']);
        $business = $this->makeBusinessWithOwner($owner);

        $shopReviewer = User::factory()->create(['status' => 'active']);
        $super = User::factory()->create(['status' => 'active']);

        PlatformPermissionGrant::query()->create([
            'user_id' => $shopReviewer->id,
            'permission_code' => 'review_shop_approvals',
            'granted_by_user_id' => $super->id,
            'granted_at' => now(),
        ]);

        PlatformPermissionGrant::query()->create([
            'user_id' => $shopReviewer->id,
            'permission_code' => 'revoke_shop_approvals',
            'granted_by_user_id' => $super->id,
            'granted_at' => now(),
        ]);

        $supplierVerification = Verification::query()->create([
            'verification_type_code' => 'supplier_approval',
            'business_id' => $business->id,
            'requested_by_user_id' => $owner->id,
            'status' => 'pending',
            'requested_at' => now(),
        ]);

        $shopVerification = Verification::query()->create([
            'verification_type_code' => 'shop_approval',
            'business_id' => $business->id,
            'requested_by_user_id' => $owner->id,
            'status' => 'pending',
            'requested_at' => now(),
        ]);

        $service = app(SupplierApprovalReviewService::class);

        // Shop reviewer CANNOT approve/requestInfo/reject supplier approval.
        $this->assertThrows(
            fn () => $service->approve($supplierVerification->id, $shopReviewer, 'No'),
            AuthorizationException::class,
        );
        $this->assertThrows(
            fn () => $service->requestInfo($supplierVerification->id, $shopReviewer, 'No'),
            AuthorizationException::class,
        );
        $this->assertThrows(
            fn () => $service->reject($supplierVerification->id, $shopReviewer, 'No'),
            AuthorizationException::class,
        );

        // Shop reviewer CAN approve and revoke shop approval.
        $approvedShop = $service->approve($shopVerification->id, $shopReviewer, 'Shop ok');
        $this->assertSame('approved', $approvedShop->status);

        $revokedShop = $service->revoke($shopVerification->id, $shopReviewer, 'Shop revoked');
        $this->assertSame('revoked', $revokedShop->status);
    }

    public function test_conflict_of_interest_and_invalid_transitions_are_blocked(): void
    {
        $admin = $this->makeAdmin();
        $business = $this->makeBusinessWithOwner($admin);

        $verification = Verification::query()->create([
            'verification_type_code' => 'supplier_approval',
            'business_id' => $business->id,
            'requested_by_user_id' => User::factory()->create(['status' => 'active'])->id,
            'status' => 'pending',
            'requested_at' => now(),
        ]);

        $service = app(SupplierApprovalReviewService::class);

        $this->assertThrows(
            fn () => $service->approve($verification->id, $admin, 'Self biz'),
            AuthorizationException::class,
        );
        $this->assertThrows(
            fn () => $service->requestInfo($verification->id, $admin, 'Need info'),
            AuthorizationException::class,
        );

        // Cannot revoke a pending request.
        $otherAdmin = $this->makeAdmin();
        $this->assertThrows(
            fn () => $service->revoke($verification->id, $otherAdmin, 'Not approved'),
            ConflictHttpException::class,
        );
    }

    private function makeAdmin(): User
    {
        $admin = User::factory()->create(['status' => 'active']);

        PlatformRoleAssignment::query()->create([
            'user_id' => $admin->id,
            'role_code' => 'platform_admin',
            'granted_at' => now()->subMinute(),
        ]);

        return $admin;
    }

    private function makeBusinessWithOwner(User $owner): Business
    {
        $business = Business::query()->create([
            'name' => 'Stage 3A Business',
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
