<?php

declare(strict_types=1);

namespace App\Support\Platform;

use App\Models\User;

/**
 * Immutable context passed when a platform administrator performs an authorized
 * operation on behalf of a commercial business.
 *
 * Preserves the real administrator identity without creating or impersonating
 * any business membership.
 */
final readonly class PlatformActionContext
{
    public function __construct(
        public User $actor,
        public string $ability,
        public string $businessId,
        public ?string $reason = null,
        public string $source = 'filament_admin',
    ) {}
}
