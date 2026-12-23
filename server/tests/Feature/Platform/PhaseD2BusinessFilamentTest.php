<?php

declare(strict_types=1);

namespace Tests\Feature\Platform;

use App\Filament\Resources\Businesses\BusinessResource;
use App\Filament\Resources\Businesses\Pages\ListBusinesses;
use App\Filament\Resources\Businesses\Pages\ViewBusiness;
use App\Filament\Resources\Businesses\RelationManagers\ContactsRelationManager;
use App\Filament\Resources\Businesses\RelationManagers\LocationsRelationManager;
use App\Filament\Resources\Businesses\RelationManagers\MembershipsRelationManager;
use App\Models\AuditLog;
use App\Models\Business;
use App\Models\PlatformPermissionGrant;
use App\Models\PlatformRoleAssignment;
use App\Models\User;
use Database\Seeders\BusinessRoleSeeder;
use Database\Seeders\PlatformRbacSeeder;
use Filament\Facades\Filament;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Livewire\Livewire;
use Tests\TestCase;

final class PhaseD2BusinessFilamentTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        $this->seed([
            BusinessRoleSeeder::class,
            PlatformRbacSeeder::class,
        ]);

        Filament::setCurrentPanel(Filament::getPanel('admin'));
    }

    public function test_regular_user_cannot_access_business_pages(): void
    {
        $user = User::factory()->create(['status' => 'active']);
        $business = $this->makeBusinessWithOwner(User::factory()->create(['status' => 'active']));

        $this->actingAs($user)
            ->get(BusinessResource::getUrl('index'))
            ->assertForbidden();

        $this->actingAs($user)
            ->get(BusinessResource::getUrl('view', ['record' => $business]))
            ->assertForbidden();
    }

    public function test_supervisor_can_view_business_but_cannot_see_or_call_mutation_actions(): void
    {
        $supervisor = $this->makeRoleUser('platform_supervisor');
        $owner = User::factory()->create(['status' => 'active']);
        $business = $this->makeBusinessWithOwner($owner);
        $membership = $business->memberships()->firstOrFail();

        $this->actingAs($supervisor);

        Livewire::test(ListBusinesses::class)
            ->assertOk()
            ->assertCanSeeTableRecords([$business]);

        Livewire::test(ViewBusiness::class, ['record' => $business->getRouteKey()])
            ->assertOk()
            ->assertActionHidden('editBusiness')
            ->assertActionHidden('changeStatus');

        Livewire::test(LocationsRelationManager::class, [
            'ownerRecord' => $business,
            'pageClass' => ViewBusiness::class,
        ])
            ->assertOk()
            ->assertTableActionHidden('createLocation');

        Livewire::test(ContactsRelationManager::class, [
            'ownerRecord' => $business,
            'pageClass' => ViewBusiness::class,
        ])
            ->assertOk()
            ->assertTableActionHidden('addContact');

        Livewire::test(MembershipsRelationManager::class, [
            'ownerRecord' => $business,
            'pageClass' => ViewBusiness::class,
        ])
            ->assertOk()
            ->assertTableActionHidden('updateMembership', $membership)
            ->assertDontSee('attendance_pin');
    }

    public function test_admin_can_edit_business_and_change_status_via_d1_with_audit_logs(): void
    {
        $admin = $this->makeRoleUser('platform_admin');
        $owner = User::factory()->create(['status' => 'active']);
        $business = $this->makeBusinessWithOwner($owner);

        $this->actingAs($admin);

        Livewire::test(ViewBusiness::class, ['record' => $business->getRouteKey()])
            ->callAction('editBusiness', [
                'name' => 'Filament Updated Business',
                'legal_name' => 'Filament Legal LLC',
                'description' => 'Updated from D2 UI',
                'reason' => 'Support request',
            ])
            ->assertNotified('تم تحديث بيانات النشاط التجاري بنجاح')
            ->callAction('changeStatus', [
                'status' => 'suspended',
                'reason' => 'Policy review',
            ])
            ->assertNotified('تم تحديث حالة النشاط التجاري بنجاح');

        $business->refresh();
        $this->assertSame('Filament Updated Business', $business->name);
        $this->assertSame('suspended', $business->status);

        // No forged business membership for the platform admin.
        $this->assertDatabaseMissing('business_memberships', [
            'business_id' => $business->id,
            'user_id' => $admin->id,
        ]);

        $this->assertDatabaseHas(AuditLog::class, [
            'action' => 'business.updated',
            'actor_user_id' => $admin->id,
            'acting_on_behalf_of_business_id' => $business->id,
            'outcome' => 'succeeded',
        ]);
        $this->assertDatabaseHas(AuditLog::class, [
            'action' => 'business.status_changed',
            'actor_user_id' => $admin->id,
            'acting_on_behalf_of_business_id' => $business->id,
            'outcome' => 'succeeded',
        ]);
    }

    public function test_locations_relation_manager_enforces_primary_rules_via_d1(): void
    {
        $admin = $this->makeRoleUser('platform_admin');
        $owner = User::factory()->create(['status' => 'active']);
        $business = $this->makeBusinessWithOwner($owner);

        $this->actingAs($admin);

        $component = Livewire::test(LocationsRelationManager::class, [
            'ownerRecord' => $business,
            'pageClass' => ViewBusiness::class,
        ]);

        $component
            ->callTableAction('createLocation', data: [
                'name' => 'Main Branch',
                'type' => 'branch',
                'timezone' => 'Asia/Aden',
                'country_code' => 'YE',
                'status' => 'active',
                'reason' => 'Initial branch',
            ])
            ->assertNotified('تم إضافة الموقع بنجاح');

        $mainLocation = $business->locations()->where('name', 'Main Branch')->firstOrFail();

        $component
            ->callTableAction('setPrimaryLocation', record: $mainLocation, data: ['reason' => 'Set primary'])
            ->assertNotified('تم تعيين الموقع الرئيسي بنجاح');

        $this->assertTrue((bool) $mainLocation->refresh()->is_primary);

        // Primary location cannot be closed directly.
        $component
            ->callTableAction('editLocation', record: $mainLocation, data: [
                'name' => 'Main Branch',
                'type' => 'branch',
                'timezone' => 'Asia/Aden',
                'country_code' => 'YE',
                'status' => 'closed',
                'reason' => 'Attempt close primary',
            ])
            ->assertNotified('تعذر تحديث الموقع');

        $this->assertSame('active', $mainLocation->refresh()->status);
    }

    public function test_contacts_and_memberships_enforce_validation_and_last_owner_protection(): void
    {
        $admin = $this->makeRoleUser('platform_admin');
        $owner = User::factory()->create(['status' => 'active']);
        $business = $this->makeBusinessWithOwner($owner);
        $membership = $business->memberships()->firstOrFail();

        $this->actingAs($admin);

        // Invalid phone rejected (modal halts with danger notification).
        Livewire::test(ContactsRelationManager::class, [
            'ownerRecord' => $business,
            'pageClass' => ViewBusiness::class,
        ])
            ->callTableAction('addContact', data: [
                'type' => 'phone',
                'value' => 'bad-phone',
            ])
            ->assertNotified('تعذر إضافة وسيلة الاتصال');

        // Valid email normalized and saved via D1 service.
        Livewire::test(ContactsRelationManager::class, [
            'ownerRecord' => $business,
            'pageClass' => ViewBusiness::class,
        ])
            ->callTableAction('addContact', data: [
                'type' => 'email',
                'value' => 'SUPPORT@Example.COM',
                'label' => 'Support',
            ])
            ->assertNotified('تم إضافة وسيلة الاتصال بنجاح');

        $this->assertDatabaseHas('business_contacts', [
            'business_id' => $business->id,
            'type' => 'email',
            'value' => 'support@example.com',
        ]);

        // Sole active owner cannot be demoted or suspended.
        Livewire::test(MembershipsRelationManager::class, [
            'ownerRecord' => $business,
            'pageClass' => ViewBusiness::class,
        ])
            ->callTableAction('updateMembership', record: $membership, data: [
                'status' => 'suspended',
                'role_codes' => ['owner'],
                'reason' => 'Attempt suspend sole owner',
            ])
            ->assertNotified('تعذر تحديث العضوية')
            ->assertDontSee('attendance_pin');

        $this->assertSame('active', $membership->refresh()->status);
    }

    public function test_location_only_operator_cannot_edit_business_or_memberships(): void
    {
        $granter = $this->makeRoleUser('platform_super_admin');
        $operator = User::factory()->create(['status' => 'active']);

        foreach (['access_platform_panel', 'view_businesses', 'manage_business_locations'] as $perm) {
            PlatformPermissionGrant::query()->create([
                'user_id' => $operator->id,
                'permission_code' => $perm,
                'granted_by_user_id' => $granter->id,
                'granted_at' => now()->subMinute(),
            ]);
        }

        $owner = User::factory()->create(['status' => 'active']);
        $business = $this->makeBusinessWithOwner($owner);
        $membership = $business->memberships()->firstOrFail();

        $this->actingAs($operator);

        Livewire::test(ViewBusiness::class, ['record' => $business->getRouteKey()])
            ->assertOk()
            ->assertActionHidden('editBusiness')
            ->assertActionHidden('changeStatus');

        Livewire::test(ContactsRelationManager::class, [
            'ownerRecord' => $business,
            'pageClass' => ViewBusiness::class,
        ])
            ->assertOk()
            ->assertTableActionHidden('addContact');

        Livewire::test(MembershipsRelationManager::class, [
            'ownerRecord' => $business,
            'pageClass' => ViewBusiness::class,
        ])
            ->assertOk()
            ->assertTableActionHidden('updateMembership', $membership);

        Livewire::test(LocationsRelationManager::class, [
            'ownerRecord' => $business,
            'pageClass' => ViewBusiness::class,
        ])
            ->assertOk()
            ->assertTableActionVisible('createLocation');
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
            'name' => 'Original D2 Business',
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
