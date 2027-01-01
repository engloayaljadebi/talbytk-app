<?php

declare(strict_types=1);

namespace Tests\Feature\Business;

use App\Models\Business;
use App\Models\BusinessCategory;
use App\Models\BusinessMembership;
use App\Models\PlatformRoleAssignment;
use App\Models\User;
use App\Services\Business\BusinessMarketScope;
use App\Services\Business\BusinessOnboardingService;
use App\Services\Platform\AdminBusinessManagementService;
use App\Support\Platform\PlatformActionContext;
use Database\Seeders\BusinessCapabilitySeeder;
use Database\Seeders\BusinessRoleSeeder;
use Database\Seeders\PlatformRbacSeeder;
use Illuminate\Database\QueryException;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;
use Tests\TestCase;

final class SingleBusinessPerUserTest extends TestCase
{
    use RefreshDatabase;

    private function seedPrerequisites(): array
    {
        $this->seed(BusinessRoleSeeder::class);
        $this->seed(BusinessCapabilitySeeder::class);

        $category = BusinessCategory::query()->create([
            'code' => 'groceries_market_'.strtolower(Str::random(6)),
            'name_ar' => 'سوق مواد غذائية',
            'is_active' => true,
            'sort_order' => 1,
        ]);

        return ['category' => $category];
    }

    private function onboardingPayload(string $categoryId, string $name = 'نشاط جديد'): array
    {
        return [
            'name' => $name,
            'category_ids' => [$categoryId],
            'capabilities' => ['shop'],
            'location' => [
                'name' => 'الموقع الرئيسي',
                'type' => 'branch',
                'timezone' => 'Asia/Riyadh',
                'country_code' => 'SA',
            ],
        ];
    }

    private function createAdminWithMembershipPermission(): User
    {
        $this->seed(PlatformRbacSeeder::class);

        $admin = User::factory()->create(['status' => 'active']);
        PlatformRoleAssignment::query()->create([
            'user_id' => $admin->id,
            'role_code' => 'platform_super_admin',
            'granted_at' => now(),
        ]);

        return $admin;
    }

    public function test_user_with_active_membership_cannot_create_second_business(): void
    {
        $data = $this->seedPrerequisites();
        $user = User::factory()->create(['status' => 'active']);
        $existingBusiness = Business::create(['name' => 'نشاط أول', 'status' => 'active']);
        $existingBusiness->memberships()->create([
            'user_id' => $user->id,
            'status' => 'active',
            'joined_at' => now(),
            'left_at' => null,
        ]);

        $this->expectException(ValidationException::class);

        app(BusinessOnboardingService::class)->create(
            $user,
            $this->onboardingPayload($data['category']->id, 'نشاط ثانٍ'),
        );
    }

    public function test_user_with_suspended_membership_cannot_create_second_business(): void
    {
        $data = $this->seedPrerequisites();
        $user = User::factory()->create(['status' => 'active']);
        $existingBusiness = Business::create(['name' => 'نشاط موقوف العضوية', 'status' => 'active']);
        $existingBusiness->memberships()->create([
            'user_id' => $user->id,
            'status' => 'suspended',
            'joined_at' => now(),
            'left_at' => null,
        ]);

        $this->expectException(ValidationException::class);

        app(BusinessOnboardingService::class)->create(
            $user,
            $this->onboardingPayload($data['category']->id, 'نشاط ثانٍ'),
        );
    }

    public function test_user_whose_previous_membership_is_left_can_create_new_business(): void
    {
        $data = $this->seedPrerequisites();
        $user = User::factory()->create(['status' => 'active']);
        $oldBusiness = Business::create(['name' => 'نشاط سابق', 'status' => 'active']);
        $oldBusiness->memberships()->create([
            'user_id' => $user->id,
            'status' => 'left',
            'joined_at' => now()->subDays(30),
            'left_at' => now()->subDay(),
        ]);

        $newBusiness = app(BusinessOnboardingService::class)->create(
            $user,
            $this->onboardingPayload($data['category']->id, 'نشاط جديد مسموح'),
        );

        $this->assertSame('active', $newBusiness->status);
        $this->assertSame(
            1,
            BusinessMembership::query()
                ->where('user_id', $user->id)
                ->where('status', '!=', 'left')
                ->whereNull('left_at')
                ->count(),
        );
    }

    public function test_postgresql_unique_index_rejects_second_current_membership_for_same_user(): void
    {
        $this->assertSame('pgsql', DB::getDriverName());

        $user = User::factory()->create(['status' => 'active']);
        $b1 = Business::create(['name' => 'نشاط 1', 'status' => 'active']);
        $b2 = Business::create(['name' => 'نشاط 2', 'status' => 'active']);

        $b1->memberships()->create([
            'user_id' => $user->id,
            'status' => 'active',
            'joined_at' => now(),
            'left_at' => null,
        ]);

        $this->expectException(QueryException::class);

        $b2->memberships()->create([
            'user_id' => $user->id,
            'status' => 'suspended',
            'joined_at' => now(),
            'left_at' => null,
        ]);
    }

    public function test_admin_cannot_reactivate_old_membership_while_another_current_membership_exists(): void
    {
        $this->seedPrerequisites();
        $admin = $this->createAdminWithMembershipPermission();
        $user = User::factory()->create(['status' => 'active']);

        $b1 = Business::create(['name' => 'نشاط 1', 'status' => 'active']);
        $b2 = Business::create(['name' => 'نشاط 2', 'status' => 'active']);

        $oldMembership = $b1->memberships()->create([
            'user_id' => $user->id,
            'status' => 'left',
            'joined_at' => now()->subDays(10),
            'left_at' => now()->subDays(2),
        ]);
        $oldMembership->roles()->attach('staff', ['assigned_at' => now()]);

        $currentMembership = $b2->memberships()->create([
            'user_id' => $user->id,
            'status' => 'suspended',
            'joined_at' => now()->subDay(),
            'left_at' => null,
        ]);
        $currentMembership->roles()->attach('staff', ['assigned_at' => now()]);

        $context = new PlatformActionContext(
            actor: $admin,
            ability: 'manage_business_memberships',
            businessId: (string) $b1->id,
            reason: 'اختبار منع إعادة التفعيل مع عضوية أخرى موقوفة',
            source: 'test',
        );

        try {
            app(AdminBusinessManagementService::class)->updateMembership(
                $context,
                $b1,
                $oldMembership,
                'active',
                ['staff'],
            );
            $this->fail('Expected ValidationException when reactivating membership while another suspended membership exists.');
        } catch (ValidationException) {
            $this->assertSame('left', $oldMembership->fresh()->status);
        }

        // End the suspended membership formally first, then reactivation succeeds.
        $currentMembership->update(['status' => 'left', 'left_at' => now()]);

        $reactivated = app(AdminBusinessManagementService::class)->updateMembership(
            $context,
            $b1,
            $oldMembership,
            'active',
            ['staff'],
        );

        $this->assertSame('active', $reactivated->status);
    }

    public function test_business_market_scope_returns_empty_for_inactive_user_and_ignores_left_memberships(): void
    {
        $data = $this->seedPrerequisites();
        $user = User::factory()->create(['status' => 'suspended']);
        $business = Business::create(['name' => 'نشاط', 'status' => 'active']);
        $business->categories()->attach($data['category']->id);
        $business->memberships()->create([
            'user_id' => $user->id,
            'status' => 'active',
            'joined_at' => now(),
            'left_at' => null,
        ]);

        $scope = app(BusinessMarketScope::class);
        $this->assertSame([], $scope->categoryIdsFor($user));

        $user->update(['status' => 'active']);
        $this->assertSame([$data['category']->id], array_values($scope->categoryIdsFor($user)));
    }
}
