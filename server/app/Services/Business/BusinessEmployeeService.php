<?php

declare(strict_types=1);

namespace App\Services\Business;

use App\Models\BusinessMembership;
use App\Models\BusinessRole;
use App\Models\User;
use App\Services\User\UserIdentityCreationService;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Support\Facades\DB;
use RuntimeException;

/**
 * Creates an active employee account and attaches it directly to an existing
 * business using the existing users, business_memberships, and membership_roles
 * tables without duplicating data.
 */
final class BusinessEmployeeService
{
    public function __construct(
        private readonly BusinessAccessService $businessAccess,
        private readonly UserIdentityCreationService $identityCreation,
    ) {}

    /**
     * @param  array{display_name: string, username: string, password: string, role_code: string}  $data
     */
    public function create(
        User $actor,
        string $businessId,
        array $data,
    ): BusinessMembership {
        return DB::transaction(function () use ($actor, $businessId, $data): BusinessMembership {
            $actorMembership = $this->businessAccess->ensureCanUpdate(
                $actor,
                $businessId,
            );

            $roleCode = $data['role_code'];
            $isOwner = $actorMembership->roles->contains(
                fn ($role): bool => $role->code === 'owner',
            );

            if ($roleCode === 'manager' && ! $isOwner) {
                throw new AuthorizationException(
                    'فقط مالك النشاط يمكنه إضافة مدير.',
                );
            }

            $roleExists = BusinessRole::query()
                ->where('code', $roleCode)
                ->where('is_active', true)
                ->exists();

            if (! $roleExists) {
                throw new RuntimeException(
                    "The requested business role '{$roleCode}' is not configured.",
                );
            }

            $employeeUser = $this->identityCreation->create([
                'username' => $data['username'],
                'display_name' => $data['display_name'],
                'password' => $data['password'],
            ]);

            $membership = BusinessMembership::query()->create([
                'user_id' => $employeeUser->id,
                'business_id' => $businessId,
                'status' => 'active',
                'joined_at' => now(),
                'left_at' => null,
            ]);

            $membership->roles()->attach($roleCode, [
                'assigned_by_membership_id' => $actorMembership->id,
                'assigned_at' => now(),
            ]);

            return $membership->load([
                'user',
                'roles' => fn ($query) => $query->where('business_roles.is_active', true),
            ]);
        });
    }
}
