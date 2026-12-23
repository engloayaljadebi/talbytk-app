<?php

declare(strict_types=1);

namespace App\Services\Platform;

use App\Models\Product;
use App\Models\ProductAttribute;
use App\Models\ProductAttributeOption;
use App\Models\ProductAttributeValue;
use App\Models\ProductCategory;
use App\Models\User;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;
use Illuminate\Validation\Rule;
use Illuminate\Validation\ValidationException;
use Throwable;

/**
 * Manages dynamic product attribute definitions, options, and strictly typed
 * product attribute values with cross-sector isolation and audit logging.
 */
final class ProductAttributeService
{
    public function __construct(
        private readonly PlatformPermissionResolver $permissions,
        private readonly AdminAuditLogService $audit,
    ) {}

    /** @param array<string, mixed> $input */
    public function createAttribute(User $actor, array $input): ProductAttribute
    {
        return $this->runAudited(
            $actor,
            'product_attribute.created',
            ProductAttribute::class,
            null,
            function () use ($actor, $input): ProductAttribute {
                $data = Validator::make($input, [
                    'business_category_id' => ['nullable', 'uuid', Rule::exists('business_categories', 'id')],
                    'product_category_id' => ['nullable', 'uuid', Rule::exists('product_categories', 'id')],
                    'code' => ['required', 'string', 'max:80', 'regex:/^[a-z][a-z0-9_]*$/'],
                    'name_ar' => ['required', 'string', 'min:2', 'max:150'],
                    'data_type' => ['required', Rule::in(['text', 'integer', 'decimal', 'boolean', 'select', 'multi_select'])],
                    'unit' => ['nullable', 'string', 'max:30'],
                    'is_required' => ['sometimes', 'boolean'],
                    'is_filterable' => ['sometimes', 'boolean'],
                    'sort_order' => ['sometimes', 'integer', 'min:0'],
                    'is_active' => ['sometimes', 'boolean'],
                ])->validate();

                if (! empty($data['product_category_id'])) {
                    if (empty($data['business_category_id'])) {
                        throw ValidationException::withMessages([
                            'business_category_id' => 'يجب تحديد قطاع النشاط عند ربط الخاصية بتصنيف منتج.',
                        ]);
                    }

                    $pc = ProductCategory::query()->whereKey($data['product_category_id'])->first();
                    if ($pc === null || (string) $pc->business_category_id !== (string) $data['business_category_id']) {
                        throw ValidationException::withMessages([
                            'product_category_id' => 'تصنيف المنتج لا يتبع قطاع النشاط المحدد.',
                        ]);
                    }
                }

                $attribute = ProductAttribute::query()->create([
                    'business_category_id' => $data['business_category_id'] ?? null,
                    'product_category_id' => $data['product_category_id'] ?? null,
                    'code' => $data['code'],
                    'name_ar' => $data['name_ar'],
                    'data_type' => $data['data_type'],
                    'unit' => $data['unit'] ?? null,
                    'is_required' => (bool) ($data['is_required'] ?? false),
                    'is_filterable' => (bool) ($data['is_filterable'] ?? false),
                    'sort_order' => (int) ($data['sort_order'] ?? 0),
                    'is_active' => (bool) ($data['is_active'] ?? true),
                ]);

                $this->audit->record(
                    actor: $actor,
                    action: 'product_attribute.created',
                    targetType: ProductAttribute::class,
                    targetId: (string) $attribute->id,
                    outcome: 'succeeded',
                    changes: ['after' => $attribute->only(['business_category_id', 'product_category_id', 'code', 'name_ar', 'data_type', 'is_required', 'is_active'])],
                    allowedKeys: ['business_category_id', 'product_category_id', 'code', 'name_ar', 'data_type', 'is_required', 'is_active'],
                );

                return $attribute;
            },
        );
    }

    /** @param array<string, mixed> $input */
    public function updateAttribute(User $actor, ProductAttribute $target, array $input): ProductAttribute
    {
        return $this->runAudited(
            $actor,
            'product_attribute.updated',
            ProductAttribute::class,
            (string) $target->id,
            function () use ($actor, $target, $input): ProductAttribute {
                $attribute = ProductAttribute::query()->whereKey($target->id)->lockForUpdate()->firstOrFail();

                $data = Validator::make($input, [
                    'name_ar' => ['sometimes', 'required', 'string', 'min:2', 'max:150'],
                    'unit' => ['nullable', 'string', 'max:30'],
                    'is_required' => ['sometimes', 'boolean'],
                    'is_filterable' => ['sometimes', 'boolean'],
                    'sort_order' => ['sometimes', 'integer', 'min:0'],
                    'is_active' => ['sometimes', 'boolean'],
                ])->validate();

                if (array_key_exists('is_active', $data) && ! (bool) $data['is_active'] && $attribute->is_active) {
                    if ($attribute->values()->exists()) {
                        throw ValidationException::withMessages([
                            'is_active' => 'لا يمكن تعطيل خاصية مستخدمة في منتجات قائمة.',
                        ]);
                    }
                }

                $before = $attribute->only(['name_ar', 'unit', 'is_required', 'is_filterable', 'sort_order', 'is_active']);
                $attribute->fill($data)->save();

                $this->audit->record(
                    actor: $actor,
                    action: 'product_attribute.updated',
                    targetType: ProductAttribute::class,
                    targetId: (string) $attribute->id,
                    outcome: 'succeeded',
                    changes: ['before' => $before, 'after' => $attribute->only(['name_ar', 'unit', 'is_required', 'is_filterable', 'sort_order', 'is_active'])],
                    allowedKeys: ['name_ar', 'unit', 'is_required', 'is_filterable', 'sort_order', 'is_active'],
                );

                return $attribute->refresh();
            },
        );
    }

    /** @param array<string, mixed> $input */
    public function createOption(User $actor, ProductAttribute $attribute, array $input): ProductAttributeOption
    {
        return $this->runAudited(
            $actor,
            'product_attribute_option.created',
            ProductAttributeOption::class,
            null,
            function () use ($actor, $attribute, $input): ProductAttributeOption {
                $lockedAttr = ProductAttribute::query()->whereKey($attribute->id)->lockForUpdate()->firstOrFail();

                if (! in_array($lockedAttr->data_type, ['select', 'multi_select'], true)) {
                    throw ValidationException::withMessages([
                        'attribute_id' => 'لا يمكن إضافة خيارات إلا للخصائص من نوع select أو multi_select.',
                    ]);
                }

                $data = Validator::make($input, [
                    'code' => [
                        'required',
                        'string',
                        'max:80',
                        'regex:/^[a-z][a-z0-9_]*$/',
                        Rule::unique('product_attribute_options', 'code')
                            ->where('attribute_id', $lockedAttr->id),
                    ],
                    'label_ar' => ['required', 'string', 'min:1', 'max:150'],
                    'sort_order' => ['sometimes', 'integer', 'min:0'],
                    'is_active' => ['sometimes', 'boolean'],
                ])->validate();

                $option = ProductAttributeOption::query()->create([
                    'attribute_id' => $lockedAttr->id,
                    'code' => $data['code'],
                    'label_ar' => $data['label_ar'],
                    'sort_order' => (int) ($data['sort_order'] ?? 0),
                    'is_active' => (bool) ($data['is_active'] ?? true),
                ]);

                $this->audit->record(
                    actor: $actor,
                    action: 'product_attribute_option.created',
                    targetType: ProductAttributeOption::class,
                    targetId: (string) $option->id,
                    outcome: 'succeeded',
                    changes: ['after' => $option->only(['attribute_id', 'code', 'label_ar', 'sort_order', 'is_active'])],
                    allowedKeys: ['attribute_id', 'code', 'label_ar', 'sort_order', 'is_active'],
                );

                return $option;
            },
        );
    }

    public function setProductValue(Product $product, ProductAttribute $attribute, mixed $rawValue): ProductAttributeValue
    {
        return DB::transaction(function () use ($product, $attribute, $rawValue): ProductAttributeValue {
            $lockedProduct = Product::query()->whereKey($product->id)->lockForUpdate()->firstOrFail();
            $lockedAttr = ProductAttribute::query()->whereKey($attribute->id)->lockForUpdate()->firstOrFail();

            if (! $lockedAttr->is_active) {
                throw ValidationException::withMessages([
                    'attribute_id' => 'لا يمكن تعيين قيمة لخاصية غير نشطة.',
                ]);
            }

            // Sector isolation check.
            if ($lockedAttr->business_category_id !== null) {
                $supplierSectorId = $lockedProduct->supplier()->first()?->categories()->value('business_categories.id');
                if ((string) $supplierSectorId !== (string) $lockedAttr->business_category_id) {
                    throw ValidationException::withMessages([
                        'attribute_id' => 'هذه الخاصية لا تتبع قطاع النشاط التجاري الخاص بالمورد.',
                    ]);
                }
            }

            if ($lockedAttr->product_category_id !== null && (string) $lockedProduct->product_category_id !== (string) $lockedAttr->product_category_id) {
                throw ValidationException::withMessages([
                    'attribute_id' => 'هذه الخاصية مخصصة لتصنيف منتج مختلف.',
                ]);
            }

            $columns = $this->normalizeTypedValue($lockedAttr, $rawValue);

            $existing = ProductAttributeValue::query()
                ->where('product_id', $lockedProduct->id)
                ->where('attribute_id', $lockedAttr->id)
                ->lockForUpdate()
                ->first();

            if ($existing !== null) {
                $existing->fill($columns)->save();

                return $existing->refresh();
            }

            return ProductAttributeValue::query()->create([
                'product_id' => $lockedProduct->id,
                'attribute_id' => $lockedAttr->id,
                ...$columns,
            ]);
        }, 3);
    }

    /**
     * @return array{
     *     value_text: ?string,
     *     value_number: int|float|string|null,
     *     value_boolean: ?bool,
     *     option_id: ?string,
     *     multi_option_ids: ?list<string>
     * }
     */
    private function normalizeTypedValue(ProductAttribute $attribute, mixed $rawValue): array
    {
        $base = [
            'value_text' => null,
            'value_number' => null,
            'value_boolean' => null,
            'option_id' => null,
            'multi_option_ids' => null,
        ];

        return match ($attribute->data_type) {
            'text' => (function () use ($base, $rawValue): array {
                if (! is_string($rawValue) || trim($rawValue) === '') {
                    throw ValidationException::withMessages(['value' => 'يجب إدخال قيمة نصية صالحة.']);
                }
                $base['value_text'] = trim($rawValue);

                return $base;
            })(),
            'integer' => (function () use ($base, $rawValue): array {
                if (! is_int($rawValue)) {
                    throw ValidationException::withMessages(['value' => 'يجب إدخال عدد صحيح صالح.']);
                }
                $base['value_number'] = $rawValue;

                return $base;
            })(),
            'decimal' => (function () use ($base, $rawValue): array {
                if (! is_int($rawValue) && ! is_float($rawValue)) {
                    throw ValidationException::withMessages(['value' => 'يجب إدخال قيمة رقمية عشرية صالحة.']);
                }
                $base['value_number'] = $rawValue;

                return $base;
            })(),
            'boolean' => (function () use ($base, $rawValue): array {
                if (! is_bool($rawValue)) {
                    throw ValidationException::withMessages(['value' => 'يجب إدخال قيمة منطقية (true/false).']);
                }
                $base['value_boolean'] = $rawValue;

                return $base;
            })(),
            'select' => (function () use ($base, $attribute, $rawValue): array {
                if (! is_string($rawValue) || $rawValue === '') {
                    throw ValidationException::withMessages(['value' => 'يجب اختيار قيمة صالحة.']);
                }

                $option = ProductAttributeOption::query()
                    ->whereKey($rawValue)
                    ->where('attribute_id', $attribute->id)
                    ->where('is_active', true)
                    ->first();

                if ($option === null) {
                    throw ValidationException::withMessages(['value' => 'الخيار المحدد غير صالح أو لا يتبع هذه الخاصية.']);
                }

                $base['option_id'] = (string) $option->id;

                return $base;
            })(),
            'multi_select' => (function () use ($base, $attribute, $rawValue): array {
                if (! is_array($rawValue) || $rawValue === [] || ! array_is_list($rawValue)) {
                    throw ValidationException::withMessages(['value' => 'يجب اختيار قائمة خيارات صالحة وغير فارغة.']);
                }

                $ids = array_values(array_unique(array_map('strval', $rawValue)));
                $validCount = ProductAttributeOption::query()
                    ->whereIn('id', $ids)
                    ->where('attribute_id', $attribute->id)
                    ->where('is_active', true)
                    ->count();

                if ($validCount !== count($ids)) {
                    throw ValidationException::withMessages([
                        'value' => 'تحتوي القائمة على خيارات غير نشطة أو لا تتبع هذه الخاصية.',
                    ]);
                }

                $base['multi_option_ids'] = $ids;

                return $base;
            })(),
            default => throw ValidationException::withMessages(['value' => 'نوع الخاصية غير مدعوم.']),
        };
    }

    /**
     * @template T
     *
     * @param  callable(): T  $callback
     * @return T
     */
    private function runAudited(
        User $actor,
        string $action,
        string $targetType,
        ?string $targetId,
        callable $callback,
    ): mixed {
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
                $targetType,
                $targetId,
                'denied',
                $exception->getMessage(),
            );
            throw $exception;
        } catch (Throwable $exception) {
            $this->audit->recordOutsideTransaction(
                $actor,
                $action,
                $targetType,
                $targetId,
                'failed',
                $exception->getMessage(),
            );
            throw $exception;
        }
    }
}
