<?php

declare(strict_types=1);

namespace App\Http\Controllers\Api\V1\Product;

use App\Http\Controllers\Controller;
use App\Models\Business;
use App\Models\ProductAttribute;
use App\Models\ProductAttributeOption;
use App\Models\ProductCategory;
use App\Services\Business\BusinessAccessService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

final class CatalogSchemaController extends Controller
{
    public function __construct(
        private readonly BusinessAccessService $businessAccessService,
    ) {}

    public function allCategories(): JsonResponse
    {
        $categories = ProductCategory::query()
            ->where('is_active', true)
            ->where(function ($query): void {
                $query
                    ->whereNull('business_category_id')
                    ->orWhereHas('businessCategory', fn ($q) => $q->where('is_active', true));
            })
            ->orderBy('sort_order')
            ->orderBy('name_ar')
            ->get(['id', 'business_category_id', 'parent_id', 'code', 'name_ar', 'sort_order']);

        return response()->json([
            'data' => $categories->map(fn (ProductCategory $cat): array => [
                'id' => $cat->id,
                'business_category_id' => $cat->business_category_id,
                'parent_id' => $cat->parent_id,
                'code' => $cat->code,
                'name_ar' => $cat->name_ar,
                'sort_order' => (int) $cat->sort_order,
            ])->values()->all(),
        ]);
    }

    public function categories(Request $request, string $business): JsonResponse
    {
        $this->businessAccessService->activeMembership($request->user(), $business);

        $sectorId = Business::query()
            ->whereKey($business)
            ->firstOrFail()
            ->categories()
            ->value('business_categories.id');

        $categories = ProductCategory::query()
            ->where('is_active', true)
            ->where(function ($query) use ($sectorId): void {
                $query->whereNull('business_category_id');
                if ($sectorId !== null) {
                    $query->orWhere('business_category_id', $sectorId);
                }
            })
            ->orderBy('sort_order')
            ->orderBy('name_ar')
            ->get(['id', 'business_category_id', 'parent_id', 'code', 'name_ar', 'sort_order']);

        return response()->json([
            'data' => $categories->map(fn (ProductCategory $cat): array => [
                'id' => $cat->id,
                'business_category_id' => $cat->business_category_id,
                'parent_id' => $cat->parent_id,
                'code' => $cat->code,
                'name_ar' => $cat->name_ar,
                'sort_order' => (int) $cat->sort_order,
            ])->values()->all(),
        ]);
    }

    public function attributes(Request $request, string $business, string $productCategory): JsonResponse
    {
        $this->businessAccessService->activeMembership($request->user(), $business);

        $sectorId = Business::query()
            ->whereKey($business)
            ->firstOrFail()
            ->categories()
            ->value('business_categories.id');

        abort_if($sectorId === null, 404);

        // Enforce strict sector isolation while allowing shared global categories.
        $category = ProductCategory::query()
            ->whereKey($productCategory)
            ->where('is_active', true)
            ->where(function ($query) use ($sectorId): void {
                $query
                    ->whereNull('business_category_id')
                    ->orWhere('business_category_id', $sectorId);
            })
            ->firstOrFail();

        $attributes = ProductAttribute::query()
            ->where('is_active', true)
            ->where(function ($query) use ($sectorId, $category): void {
                $query
                    ->where(fn ($q) => $q
                        ->whereNull('business_category_id')
                        ->whereNull('product_category_id'))
                    ->orWhere(fn ($q) => $q
                        ->where('business_category_id', $sectorId)
                        ->whereNull('product_category_id'))
                    ->orWhere(fn ($q) => $q
                        ->where('business_category_id', $sectorId)
                        ->where('product_category_id', $category->id));
            })
            ->with([
                'options' => fn ($query) => $query
                    ->where('is_active', true)
                    ->orderBy('sort_order')
                    ->orderBy('label_ar'),
            ])
            ->orderBy('sort_order')
            ->orderBy('name_ar')
            ->get();

        return response()->json([
            'data' => $attributes->map(fn (ProductAttribute $attr): array => [
                'id' => $attr->id,
                'code' => $attr->code,
                'name_ar' => $attr->name_ar,
                'data_type' => $attr->data_type,
                'unit' => $attr->unit,
                'is_required' => (bool) $attr->is_required,
                'is_filterable' => (bool) $attr->is_filterable,
                'scope' => match (true) {
                    $attr->product_category_id !== null => 'product_category',
                    $attr->business_category_id !== null => 'business_category',
                    default => 'global',
                },
                'options' => $attr->options
                    ->map(fn (ProductAttributeOption $opt): array => [
                        'id' => $opt->id,
                        'code' => $opt->code,
                        'label_ar' => $opt->label_ar,
                        'sort_order' => (int) $opt->sort_order,
                    ])
                    ->values()
                    ->all(),
            ])->values()->all(),
        ]);
    }
}
