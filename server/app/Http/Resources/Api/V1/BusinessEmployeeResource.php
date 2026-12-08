<?php

declare(strict_types=1);

namespace App\Http\Resources\Api\V1;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * Lightweight employee membership representation reusing existing User and
 * BusinessMembership fields.
 */
final class BusinessEmployeeResource extends JsonResource
{
    /**
     * @return array{
     *   business_membership_id: string,
     *   user_id: string,
     *   business_id: string,
     *   username: string,
     *   display_name: string,
     *   status: string,
     *   role_code: string,
     *   joined_at: string|null
     * }
     */
    public function toArray(Request $request): array
    {
        return [
            'business_membership_id' => (string) $this->id,
            'user_id' => (string) $this->user_id,
            'business_id' => (string) $this->business_id,
            'username' => (string) $this->user->username,
            'display_name' => (string) $this->user->display_name,
            'status' => (string) $this->status,
            'role_code' => (string) ($this->roles->first()?->code ?? 'staff'),
            'joined_at' => $this->joined_at?->toISOString(),
        ];
    }
}
