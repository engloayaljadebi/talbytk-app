<?php

namespace App\Services\Product;

use App\Models\Product;
use App\Models\ProductAttribute;
use App\Models\User;
use App\Services\Business\BusinessMarketScope;
use Illuminate\Contracts\Pagination\LengthAwarePaginator;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;

class ProductDiscoveryService
{
    public function __construct(private readonly BusinessMarketScope $marketScope) {}

    /**
     * @param  array{product_category_id?: ?string, attributes?: array<string, mixed>}  $filters
     */
    public function getDiscoverableProducts(
        User $user,
        int $perPage = 20,
        array $filters = [],
    ): LengthAwarePaginator {
        $perPage = max(1, min($perPage, 100));

        $categoryIds = $this->marketScope->categoryIdsFor($user);

        $query = Product::query()
            ->whereHas('supplier.categories', fn ($query) => $query->whereIn('business_categories.id', $categoryIds))
            ->with([
                'supplier:id,name',

                'supplier.locations' => function (
                    $query
                ): void {
                    $query
                        ->select([
                            'id',
                            'business_id',
                            'administrative_area',
                            'is_primary',
                        ])
                        ->where(
                            'is_primary',
                            true,
                        );
                },
                'productCategory:id,name_ar',
            ])
            ->whereHas(
                'supplier',
                function (Builder $query): void {
                    $query
                        ->where('status', 'active')
                        ->whereNull('deleted_at');
                }
            )
            ->whereExists(function ($query): void {
                $query
                    ->select(DB::raw(1))
                    ->from('business_capability_assignments as bca')
                    ->join(
                        'business_capabilities as bc',
                        'bc.code',
                        '=',
                        'bca.capability_code'
                    )
                    ->whereColumn(
                        'bca.business_id',
                        'products.supplier_id'
                    )
                    ->where('bc.code', 'supplier')
                    ->whereNull('bc.retired_at')
                    ->whereNull('bca.disabled_at');
            });

        $productCategoryId = $filters['product_category_id'] ?? null;
        if (is_string($productCategoryId) && Str::isUuid($productCategoryId)) {
            $query->where('product_category_id', $productCategoryId);
        }

        $attrFilters = $filters['attributes'] ?? [];
        if (is_array($attrFilters) && $attrFilters !== []) {
            $filterableIds = array_values(array_filter(
                array_keys($attrFilters),
                static fn (mixed $id): bool => is_string($id) && Str::isUuid($id),
            ));

            if ($filterableIds !== []) {
                $allowedAttributes = ProductAttribute::query()
                    ->whereIn('id', $filterableIds)
                    ->where('is_active', true)
                    ->where('is_filterable', true)
                    ->get(['id', 'data_type'])
                    ->keyBy('id');

                foreach ($attrFilters as $attributeId => $rawFilterValue) {
                    $attr = $allowedAttributes->get((string) $attributeId);
                    if ($attr === null) {
                        continue;
                    }

                    $query->whereExists(function ($sub) use ($attr, $rawFilterValue): void {
                        $sub->select(DB::raw(1))
                            ->from('product_attribute_values as pav')
                            ->whereColumn('pav.product_id', 'products.id')
                            ->where('pav.attribute_id', $attr->id);

                        if (! is_scalar($rawFilterValue)) {
                            $sub->whereRaw('1 = 0');

                            return;
                        }

                        $stringValue = (string) $rawFilterValue;

                        match ($attr->data_type) {
                            'select' => Str::isUuid($stringValue)
                                ? $sub->where('pav.option_id', $stringValue)
                                : $sub->whereRaw('1 = 0'),
                            'multi_select' => Str::isUuid($stringValue)
                                ? $sub->whereJsonContains('pav.multi_option_ids', $stringValue)
                                : $sub->whereRaw('1 = 0'),
                            'boolean' => $sub->where('pav.value_boolean', filter_var($rawFilterValue, FILTER_VALIDATE_BOOLEAN)),
                            'integer', 'decimal' => is_numeric($rawFilterValue)
                                ? $sub->where('pav.value_number', (float) $rawFilterValue)
                                : $sub->whereRaw('1 = 0'),
                            default => $sub->where('pav.value_text', $stringValue),
                        };
                    });
                }
            }
        }

        return $query
            ->orderByDesc('created_at')
            ->orderByDesc('id')
            ->paginate($perPage);
    }
}
