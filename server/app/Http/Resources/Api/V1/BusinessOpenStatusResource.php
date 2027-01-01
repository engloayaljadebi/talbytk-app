<?php

namespace App\Http\Resources\Api\V1;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @property array{is_open: bool|null, has_hours: bool, timezone: string} $resource
 */
class BusinessOpenStatusResource extends JsonResource
{
    /**
     * @return array{is_open: bool|null, has_hours: bool, timezone: string}
     */
    public function toArray(Request $request): array
    {
        return [
            'is_open' => $this->resource['is_open'] === null
                ? null
                : (bool) $this->resource['is_open'],
            'has_hours' => (bool) $this->resource['has_hours'],
            'timezone' => (string) $this->resource['timezone'],
        ];
    }
}
