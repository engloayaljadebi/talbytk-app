<?php

namespace App\Http\Resources\Api\V1;

use App\Support\PublicDiskUrl;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class ProductResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        /*
         * ProductResource must not trigger hidden lazy queries.
         *
         * Product Discovery and Product Publishing are responsible for
         * eager-loading supplier.locations.
         */
        $primarySupplierLocation =
            $this->supplier->relationLoaded('locations')
                ? $this->supplier->locations->firstWhere(
                    'is_primary',
                    true,
                )
                : null;

        return [
            /** @format uuid */
            'id' => $this->id,

            /** @format uuid */
            'supplier_id' => $this->supplier_id,

            'supplier_name' => $this->supplier->name,

            /** @var string|null */
            'supplier_governorate' => $primarySupplierLocation?->administrative_area,

            'name' => $this->name,

            /** @var string|null */
            'description' => $this->description,

            'category' => $this->category,
            'brand' => $this->brand,

            'price' => (float) $this->price,

            /** @var int */
            'quantity' => (int) $this->quantity,

            /** @var bool */
            'is_available' => (bool) $this->is_available,

            /** @var int */
            'version' => (int) $this->version,

            /** @var string|null */
            'image_url' => PublicDiskUrl::resolve(
                $this->image_url,
            ),

            /** @var string[] */
            'colors' => $this->colors ?? [],

            'discount' => (float) $this->discount,
            'rating' => (float) $this->rating,

            /** @var string|null */
            'product_category_id' => $this->product_category_id,

            /** @var string|null */
            'product_category_name' => $this->whenLoaded(
                'productCategory',
                fn (): ?string => $this->productCategory?->name_ar,
            ),

            'attributes' => $this->whenLoaded(
                'attributeValues',
                function (): array {
                    return $this->attributeValues
                        ->map(function ($value): array {
                            $attr = $value->relationLoaded('attribute') ? $value->attribute : null;
                            $option = $value->relationLoaded('option') ? $value->option : null;

                            $resolved = match (true) {
                                $value->value_text !== null => $value->value_text,
                                $value->value_number !== null => (float) $value->value_number,
                                $value->value_boolean !== null => (bool) $value->value_boolean,
                                $value->option_id !== null => [
                                    'id' => $value->option_id,
                                    'code' => $option?->code,
                                    'label_ar' => $option?->label_ar,
                                ],
                                $value->multi_option_ids !== null => $value->multi_option_ids,
                                default => null,
                            };

                            return [
                                'attribute_id' => $value->attribute_id,
                                'code' => $attr?->code,
                                'name_ar' => $attr?->name_ar,
                                'data_type' => $attr?->data_type,
                                'unit' => $attr?->unit,
                                'value' => $resolved,
                            ];
                        })
                        ->values()
                        ->all();
                },
            ),

            'created_at' => $this->created_at?->toISOString(),
            'updated_at' => $this->updated_at?->toISOString(),
        ];
    }
}
