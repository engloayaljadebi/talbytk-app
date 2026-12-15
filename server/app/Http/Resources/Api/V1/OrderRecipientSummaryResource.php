<?php

namespace App\Http\Resources\Api\V1;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class OrderRecipientSummaryResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            /** @format uuid */
            'supplier_id' => $this->supplier_id,

            /** @var string */
            'supplier_name' => $this->supplier_name,
        ];
    }
}
