<?php

declare(strict_types=1);

namespace Tests\Feature\Database;

use App\Models\Business;
use App\Models\User;
use Database\Seeders\BusinessCapabilitySeeder;
use Database\Seeders\BusinessRoleSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Tests\TestCase;

final class EnableFullBusinessPermissionsMigrationTest extends TestCase
{
    use RefreshDatabase;

    public function test_migration_approves_all_existing_businesses_grants_both_capabilities_and_promotes_active_members(): void
    {
        $this->seed(BusinessRoleSeeder::class);
        $this->seed(BusinessCapabilitySeeder::class);

        $owner = User::factory()->create(['status' => 'active']);
        $staff = User::factory()->create(['status' => 'active']);

        $business = Business::query()->create([
            'name' => 'Legacy Supplier',
            'status' => 'active',
        ]);

        $ownerMembership = $business->memberships()->create([
            'user_id' => $owner->id,
            'status' => 'active',
            'joined_at' => now(),
        ]);
        $ownerMembership->roles()->attach('owner', ['assigned_at' => now()]);

        $staffMembership = $business->memberships()->create([
            'user_id' => $staff->id,
            'status' => 'active',
            'joined_at' => now(),
        ]);
        $staffMembership->roles()->attach('staff', ['assigned_at' => now()]);

        // Historical rejected record plus a current pending supplier request.
        DB::table('verifications')->insert([
            [
                'id' => (string) Str::uuid(),
                'verification_type_code' => 'supplier_approval',
                'user_id' => null,
                'business_id' => $business->id,
                'requested_by_user_id' => $owner->id,
                'reviewed_by_user_id' => null,
                'status' => 'rejected',
                'requested_at' => now()->subDays(2),
                'reviewed_at' => now()->subDay(),
                'expires_at' => null,
                'revoked_at' => null,
                'review_note' => 'Prior rejection',
                'created_at' => now()->subDays(2),
                'updated_at' => now()->subDay(),
            ],
            [
                'id' => (string) Str::uuid(),
                'verification_type_code' => 'supplier_approval',
                'user_id' => null,
                'business_id' => $business->id,
                'requested_by_user_id' => $owner->id,
                'reviewed_by_user_id' => null,
                'status' => 'pending',
                'requested_at' => now()->subHour(),
                'reviewed_at' => null,
                'expires_at' => null,
                'revoked_at' => null,
                'review_note' => null,
                'created_at' => now()->subHour(),
                'updated_at' => now()->subHour(),
            ],
        ]);

        // Disabled shop assignment from before the migration.
        DB::table('business_capability_assignments')->insert([
            'business_id' => $business->id,
            'capability_code' => 'shop',
            'enabled_by_membership_id' => $ownerMembership->id,
            'enabled_at' => now()->subDays(3),
            'disabled_at' => now()->subDay(),
        ]);

        $migration = require database_path(
            'migrations/2026_12_08_000001_enable_full_business_permissions_and_auto_approve.php',
        );
        $migration->up();
        // Run a second time to verify idempotency.
        $migration->up();

        $this->assertDatabaseHas('verifications', [
            'business_id' => $business->id,
            'verification_type_code' => 'supplier_approval',
            'status' => 'approved',
        ]);
        $this->assertDatabaseHas('verifications', [
            'business_id' => $business->id,
            'verification_type_code' => 'shop_approval',
            'status' => 'approved',
        ]);
        $this->assertDatabaseHas('verifications', [
            'business_id' => $business->id,
            'verification_type_code' => 'supplier_approval',
            'status' => 'rejected',
        ]);

        $this->assertDatabaseHas('business_capability_assignments', [
            'business_id' => $business->id,
            'capability_code' => 'supplier',
            'disabled_at' => null,
        ]);
        $this->assertDatabaseHas('business_capability_assignments', [
            'business_id' => $business->id,
            'capability_code' => 'shop',
            'disabled_at' => null,
        ]);

        $this->assertDatabaseHas('membership_roles', [
            'membership_id' => $staffMembership->id,
            'role_code' => 'manager',
        ]);
        $this->assertDatabaseMissing('membership_roles', [
            'membership_id' => $ownerMembership->id,
            'role_code' => 'manager',
        ]);
    }
}
