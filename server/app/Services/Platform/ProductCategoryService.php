<?php

declare(strict_types=1);

namespace App\Services\Platform;

use App\Models\Business;
use App\Models\BusinessCategory;
use App\Models\Product;
use App\Models\ProductCategory;
use App\Models\User;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;
use Illuminate\Validation\Rule;
use Illuminate\Validation\ValidationException;
use Throwable;

/**
 * Manages hierarchical ProductCategories strictly scoped to a BusinessCategory
 * sector, using a PostgreSQL advisory lock to prevent concurrent cycle creation
 * or cross-sector moves.
 */
final class ProductCategoryService
{
    private const LOCK_NAMESPACE = 2304;

    private const LOCK_KEY = 20261223;

    public function __construct(
        private readonly PlatformPermissionResolver $permissions,
        private readonly AdminAuditLogService $audit,
    ) {}

    /** @param array<string, mixed> $input */
    public function create(User $actor, ?BusinessCategory $sector, array $input): ProductCategory
    {
        return $this->runAudited(
            $actor,
            'product_category.created',
            null,
            function () use ($actor, $sector, $input): ProductCategory {
                $this->acquireTreeLock();

                $uniqueCode = Rule::unique('product_categories', 'code');
                $uniqueCode = $sector !== null
                    ? $uniqueCode->where('business_category_id', $sector->id)
                    : $uniqueCode->whereNull('business_category_id');

                $data = Validator::make($input, [
                    'code' => [
                        'required',
                        'string',
                        'max:80',
                        'regex:/^[a-z][a-z0-9_]*$/',
                        $uniqueCode,
                    ],
                    'name_ar' => ['required', 'string', 'min:2', 'max:150'],
                    'parent_id' => ['nullable', 'uuid'],
                    'sort_order' => ['sometimes', 'integer', 'min:0'],
                    'is_active' => ['sometimes', 'boolean'],
                ])->validate();

                if (! empty($data['parent_id'])) {
                    $this->assertValidParent($sector?->id, (string) $data['parent_id'], null);
                }

                $category = ProductCategory::query()->create([
                    'business_category_id' => $sector?->id,
                    'parent_id' => $data['parent_id'] ?? null,
                    'code' => $data['code'],
                    'name_ar' => $data['name_ar'],
                    'sort_order' => (int) ($data['sort_order'] ?? 0),
                    'is_active' => (bool) ($data['is_active'] ?? true),
                ]);

                $this->audit->record(
                    actor: $actor,
                    action: 'product_category.created',
                    targetType: ProductCategory::class,
                    targetId: (string) $category->id,
                    outcome: 'succeeded',
                    changes: ['after' => $category->only(['business_category_id', 'parent_id', 'code', 'name_ar', 'sort_order', 'is_active'])],
                    allowedKeys: ['business_category_id', 'parent_id', 'code', 'name_ar', 'sort_order', 'is_active'],
                );

                return $category;
            },
        );
    }

    /** @param array<string, mixed> $input */
    public function update(User $actor, ProductCategory $target, array $input): ProductCategory
    {
        return $this->runAudited(
            $actor,
            'product_category.updated',
            (string) $target->id,
            function () use ($actor, $target, $input): ProductCategory {
                $this->acquireTreeLock();

                $category = ProductCategory::query()->whereKey($target->id)->lockForUpdate()->firstOrFail();

                $data = Validator::make($input, [
                    'name_ar' => ['sometimes', 'required', 'string', 'min:2', 'max:150'],
                    'sort_order' => ['sometimes', 'required', 'integer', 'min:0'],
                    'is_active' => ['sometimes', 'required', 'boolean'],
                ])->validate();

                if (array_key_exists('is_active', $data) && ! (bool) $data['is_active'] && $category->is_active) {
                    $this->assertCanDeactivate($category);
                }

                $before = $category->only(['name_ar', 'sort_order', 'is_active']);
                $category->fill($data)->save();

                $this->audit->record(
                    actor: $actor,
                    action: 'product_category.updated',
                    targetType: ProductCategory::class,
                    targetId: (string) $category->id,
                    outcome: 'succeeded',
                    changes: ['before' => $before, 'after' => $category->only(['name_ar', 'sort_order', 'is_active'])],
                    allowedKeys: ['name_ar', 'sort_order', 'is_active'],
                );

                return $category->refresh();
            },
        );
    }

    public function move(User $actor, ProductCategory $target, ?string $newParentId): ProductCategory
    {
        return $this->runAudited(
            $actor,
            'product_category.moved',
            (string) $target->id,
            function () use ($actor, $target, $newParentId): ProductCategory {
                $this->acquireTreeLock();

                $category = ProductCategory::query()->whereKey($target->id)->lockForUpdate()->firstOrFail();

                if ($category->parent_id === $newParentId) {
                    return $category;
                }

                if ($newParentId !== null) {
                    $this->assertValidParent(
                        $category->business_category_id !== null ? (string) $category->business_category_id : null,
                        $newParentId,
                        (string) $category->id,
                    );
                }

                $beforeParent = $category->parent_id;
                $category->parent_id = $newParentId;
                $category->save();

                $this->audit->record(
                    actor: $actor,
                    action: 'product_category.moved',
                    targetType: ProductCategory::class,
                    targetId: (string) $category->id,
                    outcome: 'succeeded',
                    changes: [
                        'before' => ['parent_id' => $beforeParent],
                        'after' => ['parent_id' => $newParentId],
                    ],
                    allowedKeys: ['parent_id'],
                );

                return $category->refresh();
            },
        );
    }

    public function setActive(User $actor, ProductCategory $target, bool $isActive, ?string $reason = null): ProductCategory
    {
        return $this->runAudited(
            $actor,
            'product_category.status_changed',
            (string) $target->id,
            function () use ($actor, $target, $isActive, $reason): ProductCategory {
                $this->acquireTreeLock();

                $category = ProductCategory::query()->whereKey($target->id)->lockForUpdate()->firstOrFail();

                if ($category->is_active === $isActive) {
                    return $category;
                }

                if (! $isActive) {
                    $this->assertCanDeactivate($category);
                } elseif ($category->parent_id !== null) {
                    $parent = ProductCategory::query()->whereKey($category->parent_id)->first();
                    if ($parent === null || ! $parent->is_active) {
                        throw ValidationException::withMessages([
                            'is_active' => 'يجب تفعيل الفئة الرئيسية أولاً قبل تفعيل الفئة الفرعية.',
                        ]);
                    }
                }

                $before = $category->is_active;
                $category->is_active = $isActive;
                $category->save();

                $this->audit->record(
                    actor: $actor,
                    action: 'product_category.status_changed',
                    targetType: ProductCategory::class,
                    targetId: (string) $category->id,
                    outcome: 'succeeded',
                    reason: $reason,
                    changes: ['before' => ['is_active' => $before], 'after' => ['is_active' => $isActive]],
                    allowedKeys: ['is_active'],
                );

                return $category->refresh();
            },
        );
    }

    /**
     * Links a product to a ProductCategory only if that category belongs to the
     * supplier's assigned BusinessCategory sector. Preserves legacy products.category text.
     */
    public function assignToProduct(Business $supplier, Product $product, ?ProductCategory $category): Product
    {
        return DB::transaction(function () use ($supplier, $product, $category): Product {
            $lockedProduct = Product::query()
                ->whereKey($product->id)
                ->where('supplier_id', $supplier->id)
                ->lockForUpdate()
                ->firstOrFail();

            if ($category === null) {
                $lockedProduct->product_category_id = null;
                $lockedProduct->save();

                return $lockedProduct->refresh();
            }

            $isGlobal = $category->business_category_id === null;

            if (! $isGlobal) {
                $supplierSectorId = $supplier->categories()->value('business_categories.id');
                if ($supplierSectorId === null) {
                    throw ValidationException::withMessages([
                        'product_category_id' => 'المورد غير مرتبط بأي قطاع نشاط تجاري.',
                    ]);
                }

                if ((string) $category->business_category_id !== (string) $supplierSectorId) {
                    throw ValidationException::withMessages([
                        'product_category_id' => 'تصنيف المنتج لا يتبع قطاع النشاط التجاري الخاص بالمورد.',
                    ]);
                }
            }

            if (! $category->is_active) {
                throw ValidationException::withMessages([
                    'product_category_id' => 'لا يمكن ربط منتج بتصنيف غير نشط.',
                ]);
            }

            $lockedProduct->product_category_id = $category->id;
            $lockedProduct->save();

            return $lockedProduct->refresh();
        }, 3);
    }

    /**
     * Permanently deletes a ProductCategory only when it has zero children,
     * zero products (including soft-deleted), and zero scoped attributes.
     */
    public function deleteUnused(User $actor, ProductCategory $target, ?string $reason = null): void
    {
        $this->runAudited(
            $actor,
            'product_category.deleted',
            (string) $target->id,
            function () use ($actor, $target, $reason): void {
                $this->acquireTreeLock();

                $category = ProductCategory::query()->whereKey($target->id)->lockForUpdate()->firstOrFail();

                if ($category->children()->exists()) {
                    throw ValidationException::withMessages([
                        'category' => 'لا يمكن حذف تصنيف يحتوي على تصنيفات فرعية.',
                    ]);
                }

                if (Product::query()->withTrashed()->where('product_category_id', $category->id)->exists()) {
                    throw ValidationException::withMessages([
                        'category' => 'لا يمكن حذف تصنيف مرتبط بمنتجات قائمة أو محذوفة.',
                    ]);
                }

                if ($category->attributes()->exists()) {
                    throw ValidationException::withMessages([
                        'category' => 'لا يمكن حذف تصنيف مرتبط بخصائص منتجات.',
                    ]);
                }

                $before = $category->only(['business_category_id', 'parent_id', 'code', 'name_ar', 'is_active']);
                $id = (string) $category->id;
                $category->delete();

                $this->audit->record(
                    actor: $actor,
                    action: 'product_category.deleted',
                    targetType: ProductCategory::class,
                    targetId: $id,
                    outcome: 'succeeded',
                    reason: $reason,
                    changes: ['before' => $before],
                    allowedKeys: ['business_category_id', 'parent_id', 'code', 'name_ar', 'is_active'],
                );
            },
        );
    }

    private function assertValidParent(?string $sectorId, string $parentId, ?string $movingCategoryId): void
    {
        $parent = ProductCategory::query()->whereKey($parentId)->lockForUpdate()->first();

        if ($parent === null) {
            throw ValidationException::withMessages(['parent_id' => 'التصنيف الأب غير موجود.']);
        }

        $parentSectorId = $parent->business_category_id !== null ? (string) $parent->business_category_id : null;
        if ($parentSectorId !== $sectorId) {
            throw ValidationException::withMessages([
                'parent_id' => 'لا يمكن نقل التصنيف تحت تصنيف من نطاق نشاط تجاري مختلف.',
            ]);
        }

        if (! $parent->is_active) {
            throw ValidationException::withMessages([
                'parent_id' => 'يجب اختيار تصنيف أب نشط.',
            ]);
        }

        // Cycle detection by walking upwards from the target parent.
        $visited = [];
        $currentId = (string) $parent->id;
        while ($currentId !== '') {
            if ($movingCategoryId !== null && $currentId === $movingCategoryId) {
                throw ValidationException::withMessages([
                    'parent_id' => 'لا يمكن نقل التصنيف داخل نفسه أو داخل أحد فروعه.',
                ]);
            }

            if (isset($visited[$currentId])) {
                throw ValidationException::withMessages([
                    'parent_id' => 'تحتوي شجرة تصنيفات المنتجات على علاقة دائرية.',
                ]);
            }

            $visited[$currentId] = true;
            $ancestor = ProductCategory::query()->whereKey($currentId)->first(['id', 'parent_id']);
            $currentId = $ancestor?->parent_id !== null ? (string) $ancestor->parent_id : '';
        }
    }

    private function assertCanDeactivate(ProductCategory $category): void
    {
        $subtreeIds = [(string) $category->id];
        for ($i = 0; $i < count($subtreeIds); $i++) {
            $childIds = ProductCategory::query()
                ->where('parent_id', $subtreeIds[$i])
                ->pluck('id')
                ->map(fn ($id): string => (string) $id)
                ->all();

            foreach ($childIds as $cid) {
                if (! in_array($cid, $subtreeIds, true)) {
                    $subtreeIds[] = $cid;
                }
            }
        }

        $hasProducts = Product::query()
            ->whereIn('product_category_id', $subtreeIds)
            ->exists();

        if ($hasProducts) {
            throw ValidationException::withMessages([
                'is_active' => 'لا يمكن تعطيل تصنيف مرتبط بمنتجات قائمة أو يحتوي على فروع مرتبطة بمنتجات.',
            ]);
        }
    }

    private function acquireTreeLock(): void
    {
        DB::select('SELECT pg_advisory_xact_lock(?, ?)', [self::LOCK_NAMESPACE, self::LOCK_KEY]);
    }

    /**
     * @template T
     *
     * @param  callable(): T  $callback
     * @return T
     */
    private function runAudited(User $actor, string $action, ?string $targetId, callable $callback): mixed
    {
        try {
            return DB::transaction(function () use ($actor, $callback): mixed {
                if (! $this->permissions->hasPermission($actor, 'manage_product_catalog_schema')) {
                    throw new AuthorizationException('Missing required platform permission: manage_product_catalog_schema');
                }

                return $callback();
            }, 3);
        } catch (AuthorizationException $exception) {
            $this->audit->recordOutsideTransaction(
                $actor,
                $action,
                ProductCategory::class,
                $targetId,
                'denied',
                $exception->getMessage(),
            );
            throw $exception;
        } catch (Throwable $exception) {
            $this->audit->recordOutsideTransaction(
                $actor,
                $action,
                ProductCategory::class,
                $targetId,
                'failed',
                $exception->getMessage(),
            );
            throw $exception;
        }
    }
}
