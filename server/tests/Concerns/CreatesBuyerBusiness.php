<?php

namespace Tests\Concerns;

use App\Models\Business;
use App\Models\BusinessMembership;
use App\Models\BusinessRole;
use App\Models\User;

trait CreatesBuyerBusiness
{
    protected function createBuyerBusinessFor(
        User $user,
        string $roleCode = 'owner',
        string $name = 'Buyer Business',
    ): Business {
        $business = Business::query()->create([
            'name' => $name,
            'status' => 'active',
        ]);

        $membership = BusinessMembership::query()->create([
            'user_id' => $user->id,
            'business_id' => $business->id,
            'status' => 'active',
            'joined_at' => now(),
        ]);

        $role = BusinessRole::query()->firstOrCreate(
            ['code' => $roleCode],
            ['name' => ucfirst($roleCode)],
        );

        $membership->roles()->attach($role->code);

        return $business;
    }
}
