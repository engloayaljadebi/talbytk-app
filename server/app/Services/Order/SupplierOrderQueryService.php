<?php

namespace App\Services\Order;

use App\Models\Business;
use App\Models\OrderRecipient;
use Illuminate\Support\Collection;

class SupplierOrderQueryService
{
    /**
     * Return only recipients owned by the requested supplier Business.
     *
     * Authorization is handled by BusinessPolicy before this query runs. The
     * supplier_id scope remains here as data-layer isolation and defense in depth.
     *
     * @return Collection<int, OrderRecipient>
     */
    public function receivedOrders(Business $business): Collection
    {
        return OrderRecipient::query()
            ->where('supplier_id', $business->id)
            ->with($this->receivedOrderRelations(['id', 'business_id', 'administrative_area']))
            ->orderByDesc('created_at')
            ->orderByDesc('id')
            ->get();
    }

    /**
     * Load one received order scoped to the given supplier Business.
     */
    public function receivedOrder(Business $business, OrderRecipient $recipient): OrderRecipient
    {
        return OrderRecipient::query()
            ->where('supplier_id', $business->id)
            ->whereKey($recipient->id)
            ->with($this->receivedOrderRelations(
                ['id', 'business_id', 'administrative_area', 'district', 'street_address'],
                includeContacts: true,
            ))
            ->firstOrFail();
    }

    /**
     * @param  array<int, string>  $locationColumns
     * @return array<int|string, mixed>
     */
    private function receivedOrderRelations(array $locationColumns, bool $includeContacts = false): array
    {
        $relations = [
            'order:id,order_number,buyer_business_id,buyer_business_name,status,notes,created_at,updated_at',
            'order.buyerBusiness:id',
            'order.buyerBusiness.locations' => static function ($query) use ($locationColumns): void {
                $query->select($locationColumns)
                    ->where('is_primary', true)
                    ->where('status', 'active')
                    ->orderBy('id');
            },
            'items.orderItem:id,order_id,product_id,product_name,unit_price,quantity,image_url,item_type,unit,note',
            'items.response.selection',
            'response.items',
        ];

        if ($includeContacts) {
            $relations['order.buyerBusiness.contacts'] = static function ($query): void {
                $query->select(['id', 'business_id', 'type', 'value'])
                    ->where('type', 'phone')
                    ->where('is_primary', true)
                    ->orderBy('id');
            };
        }

        return $relations;
    }
}
