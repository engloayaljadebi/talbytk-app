<?php

declare(strict_types=1);

namespace App\Services\Platform;

use App\Models\Product;
use App\Models\ProductCategory;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Gate;
use Illuminate\Support\Facades\Validator;
use Symfony\Component\HttpKernel\Exception\ConflictHttpException;

/**
 * Platform-level product moderation and audited management service.
 *
 * Preserves transactions, row locking, optimistic version control, and sector
 * isolation so admin actions never race against supplier mutations.
 */
final class AdminProductModerationService
{
    public function __construct(
        private readonly ProductCategoryService $productCategoryService,
        private readonly AdminAuditLogService $audit,
    ) {}

    public function setAvailability(
        User $admin,
        Product $target,
        bool $isAvailable,
        int $expectedVersion,
    ): Product {
        Gate::forUser($admin)->authorize('moderateProducts');

        return DB::transaction(function () use (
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

            $before = $product->is_available;
            $product->is_available = $isAvailable;
            $product->version = ((int) $product->version) + 1;
            $product->save();

            $this->audit->record(
                actor: $admin,
                action: 'product.availability_changed',
                targetType: Product::class,
                targetId: (string) $product->id,
                outcome: 'succeeded',
                changes: [
                    'before' => ['is_available' => $before],
                    'after' => ['is_available' => $isAvailable],
                ],
                allowedKeys: ['is_available'],
                businessId: (string) $product->supplier_id,
            );

            return $product->refresh();
        }, 3);
    }

    /** @param array<string, mixed> $input */
    public function updateProduct(
        User $admin,
        Product $target,
        array $input,
        int $expectedVersion,
        ?string $reason = null,
    ): Product {
        Gate::forUser($admin)->authorize('moderateProducts');

        return DB::transaction(function () use (
            $admin,
            $target,
            $input,
            $expectedVersion,
            $reason,
        ): Product {
            Gate::forUser($admin)->authorize('moderateProducts');

            $product = Product::query()
                ->whereKey($target->getKey())
                ->lockForUpdate()
                ->firstOrFail();

            if ((int) $product->version !== $expectedVersion) {
                throw new ConflictHttpException(
                    'تغيّرت بيانات المنتج قبل تنفيذ الإجراء. حدّث الصفحة وحاول مرة أخرى.',
                );
            }

            $data = Validator::make($input, [
                'name' => ['required', 'string', 'min:2', 'max:200'],
                'description' => ['nullable', 'string', 'max:5000'],
                'brand' => ['nullable', 'string', 'max:150'],
                'price' => ['required', 'numeric', 'gt:0'],
                'quantity' => ['required', 'integer', 'min:0'],
                'is_available' => ['required', 'boolean'],
                'product_category_id' => ['nullable', 'uuid', 'exists:product_categories,id'],
            ])->validate();

            $before = $product->only(['name', 'brand', 'price', 'quantity', 'is_available', 'product_category_id']);

            $product->name = trim((string) $data['name']);
            $product->description = isset($data['description']) ? (trim((string) $data['description']) ?: null) : null;
            $product->brand = trim((string) ($data['brand'] ?? ''));
            $product->price = $data['price'];
            $product->quantity = (int) $data['quantity'];
            $product->is_available = (bool) $data['is_available'];
            $product->version = ((int) $product->version) + 1;
            $product->save();

            if (array_key_exists('product_category_id', $data)) {
                $supplier = $product->supplier()->firstOrFail();
                $category = ! empty($data['product_category_id'])
                    ? ProductCategory::query()->findOrFail($data['product_category_id'])
                    : null;

                $product = $this->productCategoryService->assignToProduct($supplier, $product, $category);
            }

            $this->audit->record(
                actor: $admin,
                action: 'product.updated_by_admin',
                targetType: Product::class,
                targetId: (string) $product->id,
                outcome: 'succeeded',
                reason: $reason,
                changes: [
                    'before' => $before,
                    'after' => $product->only(['name', 'brand', 'price', 'quantity', 'is_available', 'product_category_id']),
                ],
                allowedKeys: ['name', 'brand', 'price', 'quantity', 'is_available', 'product_category_id'],
                businessId: (string) $product->supplier_id,
            );

            return $product->refresh();
        }, 3);
    }
}
