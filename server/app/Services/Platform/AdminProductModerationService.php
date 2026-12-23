<?php

declare(strict_types=1);

namespace App\Services\Platform;

use App\Models\Product;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Gate;
use Symfony\Component\HttpKernel\Exception\ConflictHttpException;

/**
 * Platform-level product moderation service.
 *
 * Preserves transactions, row locking, and optimistic version control
 * so admin actions never race against supplier mutations.
 */
final class AdminProductModerationService
{
    public function setAvailability(
        User $admin,
        Product $target,
        bool $isAvailable,
        int $expectedVersion,
    ): Product {
        Gate::forUser($admin)->authorize('moderateProducts');

        return DB::transaction(static function () use (
            $admin,
            $target,
            $isAvailable,
            $expectedVersion,
        ): Product {
            Gate::forUser($admin)->authorize('moderateProducts');

            $product = Product::query()
                ->whereKey($target->getKey())
                ->lockForUpdate()
                ->firstOrFail();

            if ((bool) $product->is_available === $isAvailable) {
                return $product;
            }

            if ((int) $product->version !== $expectedVersion) {
                throw new ConflictHttpException(
                    'تغيّرت بيانات المنتج قبل تنفيذ الإجراء. حدّث الصفحة وحاول مرة أخرى.',
                );
            }

            $product->is_available = $isAvailable;
            $product->version = ((int) $product->version) + 1;
            $product->save();

            return $product->refresh();
        }, 3);
    }
}
