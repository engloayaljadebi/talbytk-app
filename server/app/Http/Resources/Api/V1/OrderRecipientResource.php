<?php

namespace App\Http\Resources\Api\V1;

use App\Enums\Order\FulfillmentStatus;
use App\Http\Controllers\Api\V1\Order\SupplierOrderController;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class OrderRecipientResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        $hasSelection = $this->items->contains(
            static fn ($item): bool => (int) ($item->response?->selection?->selected_quantity ?? 0) > 0,
        );

        $fulfillmentStatus = $this->fulfillment_status;

        if ($fulfillmentStatus === null && $hasSelection) {
            $fulfillmentStatus = FulfillmentStatus::Confirmed;
        }

        $order = $this->order;
        $buyerBusiness = $order->relationLoaded('buyerBusiness')
            ? $order->buyerBusiness
            : null;
        $primaryLocation = $buyerBusiness?->relationLoaded('locations')
            ? $buyerBusiness->locations->first()
            : null;
        $primaryPhone = $buyerBusiness?->relationLoaded('contacts')
            ? $buyerBusiness->contacts->first()
            : null;
        $route = $request->route();
        $isDetailRequest = $request->isMethod('GET')
            && $route?->getActionName() === SupplierOrderController::class.'@show';
        $canViewProtectedContact = $isDetailRequest && $hasSelection;

        return [
            /** @format uuid */
            'id' => $this->id,

            /** @format uuid */
            'order_id' => $this->order_id,

            /** @format uuid */
            'buyer_business_id' => $this->order->buyer_business_id,

            /** @var string|null */
            'buyer_business_name' => $this->order->buyer_business_name,

            /** @var string|null */
            'buyer_business_governorate' => $primaryLocation?->administrative_area,

            /** @var string|null */
            'buyer_business_district' => $this->when($isDetailRequest, $primaryLocation?->district),

            /** @var string|null */
            'buyer_business_street_address' => $this->when(
                $canViewProtectedContact,
                $primaryLocation?->street_address,
            ),

            /** @var string|null */
            'buyer_business_contact_phone' => $this->when(
                $canViewProtectedContact,
                $primaryPhone?->value,
            ),

            /** @var string|null */
            'order_number' => $this->order->order_number,

            /** @format uuid */
            'supplier_id' => $this->supplier_id,
            'supplier_name' => $this->supplier_name,

            /** @var FulfillmentStatus|null */
            'fulfillment_status' => $fulfillmentStatus?->value,

            /** @var int */
            'fulfillment_version' => (int) $this->fulfillment_version,

            'order_status' => $this->order->status,
            'notes' => $this->order->notes,
            'items' => OrderRecipientItemResource::collection($this->items),
            'response' => new OrderRecipientResponseResource(
                $this->whenLoaded('response'),
            ),

            /** @format date-time */
            'created_at' => $this->created_at?->toISOString(),

            /** @format date-time */
            'updated_at' => $this->updated_at?->toISOString(),
        ];
    }
}
