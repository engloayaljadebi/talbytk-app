<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

return new class extends Migration
{
    public function up(): void
    {
        if (! DB::table('businesses')->exists()) {
            return;
        }

        $now = now();

        foreach (['supplier', 'shop'] as $capabilityCode) {
            DB::table('business_capabilities')->updateOrInsert(
                ['code' => $capabilityCode],
                ['retired_at' => null],
            );
        }

        foreach (['owner', 'manager'] as $roleCode) {
            DB::table('business_roles')->updateOrInsert(
                ['code' => $roleCode],
                ['is_active' => true],
            );
        }

        foreach (['supplier_approval', 'shop_approval'] as $typeCode) {
            DB::table('verification_types')->updateOrInsert(
                ['code' => $typeCode],
                ['subject_kind' => 'business', 'retired_at' => null],
            );
        }

        $businessIds = DB::table('businesses')->pluck('id');

        foreach ($businessIds as $businessId) {
            foreach ([
                'supplier' => 'supplier_approval',
                'shop' => 'shop_approval',
            ] as $capabilityCode => $verificationType) {
                $assignmentExists = DB::table('business_capability_assignments')
                    ->where('business_id', $businessId)
                    ->where('capability_code', $capabilityCode)
                    ->exists();

                if ($assignmentExists) {
                    DB::table('business_capability_assignments')
                        ->where('business_id', $businessId)
                        ->where('capability_code', $capabilityCode)
                        ->whereNotNull('disabled_at')
                        ->update([
                            'disabled_at' => null,
                        ]);
                } else {
                    DB::table('business_capability_assignments')->insert([
                        'business_id' => $businessId,
                        'capability_code' => $capabilityCode,
                        'enabled_by_membership_id' => null,
                        'enabled_at' => $now,
                        'disabled_at' => null,
                    ]);
                }

                $alreadyApproved = DB::table('verifications')
                    ->where('business_id', $businessId)
                    ->where('verification_type_code', $verificationType)
                    ->where('status', 'approved')
                    ->exists();

                if ($alreadyApproved) {
                    continue;
                }

                $pendingRow = DB::table('verifications')
                    ->where('business_id', $businessId)
                    ->where('verification_type_code', $verificationType)
                    ->where('status', 'pending')
                    ->first();

                if ($pendingRow !== null) {
                    DB::table('verifications')
                        ->where('id', $pendingRow->id)
                        ->update([
                            'status' => 'approved',
                            'reviewed_at' => $now,
                            'revoked_at' => null,
                            'expires_at' => null,
                            'review_note' => $pendingRow->review_note ?? 'Auto-approved by system migration',
                            'updated_at' => $now,
                        ]);
                } else {
                    DB::table('verifications')->insert([
                        'id' => (string) Str::uuid(),
                        'verification_type_code' => $verificationType,
                        'user_id' => null,
                        'business_id' => $businessId,
                        'requested_by_user_id' => null,
                        'reviewed_by_user_id' => null,
                        'status' => 'approved',
                        'requested_at' => $now,
                        'reviewed_at' => $now,
                        'expires_at' => null,
                        'revoked_at' => null,
                        'review_note' => 'Auto-approved by system migration',
                        'created_at' => $now,
                        'updated_at' => $now,
                    ]);
                }
            }
        }

        // Promote active business memberships that lack owner/manager roles to manager.
        $activeMembershipIds = DB::table('business_memberships')
            ->where('status', 'active')
            ->whereNotExists(function ($query): void {
                $query->select(DB::raw(1))
                    ->from('membership_roles')
                    ->whereColumn('membership_roles.membership_id', 'business_memberships.id')
                    ->whereIn('membership_roles.role_code', ['owner', 'manager']);
            })
            ->pluck('id');

        foreach ($activeMembershipIds as $membershipId) {
            DB::table('membership_roles')->insertOrIgnore([
                'membership_id' => $membershipId,
                'role_code' => 'manager',
                'assigned_by_membership_id' => null,
                'assigned_at' => $now,
            ]);
        }
    }

    public function down(): void
    {
        // Data backfill migration intentionally does not revoke capabilities or roles on rollback.
    }
};
