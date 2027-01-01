<?php

namespace App\Services\Order;

use App\Models\Business;
use App\Models\BusinessMembership;
use App\Models\Order;
use App\Models\Product;
use App\Models\User;
use App\Services\Business\BusinessMarketScope;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Database\Eloquent\Collection;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;
use Symfony\Component\HttpKernel\Exception\ConflictHttpException;

/*
|--------------------------------------------------------------------------
| Order Service
|--------------------------------------------------------------------------
|
| Creates an Order aggregate while preserving idempotency and resolving
| all commercial Product/Supplier data from the server.
|
| Client values are intent/concurrency expectations only.
|
*/
class OrderService
{
    public function __construct(
        private readonly OrderAggregateStatusResolver $aggregateStatusResolver,
        private readonly BusinessMarketScope $marketScope,
    ) {}

    /**
     * Create a new order for the authenticated user.
     *
     * Each item is either a catalog item (product_id, quantity,
     * expected_unit_price, expected_supplier_id) or a manual item
     * (item_type=manual, name, unit_price, quantity, unit, note).
     *
     * @param array{
     *     notes?: string|null,
     *     supplier_ids: array<int, string>,
     *     items: array<int, array<string, mixed>>
     * } $data
     */
    public function create(
        User $user,
        array $data,
        string $idempotencyKey,
    ): Order {
        $legacyPayloadData = $data;

        $legacyPayloadData['supplier_ids'] = collect(
            $data['supplier_ids'],
        )
            ->map(
                static fn (mixed $id): string => trim((string) $id),
            )
            ->unique()
            ->sort()
            ->values()
            ->all();

        $legacyPayloadHash = $this->payloadHash($legacyPayloadData);
        $payloadHash = $this->canonicalPayloadHash($legacyPayloadData);

        /*
         * A successful logical operation must be replayable even if Product
         * price, stock or supplier state changed after the original success.
         */
        $existingOrder = $user->orders()
            ->where('idempotency_key', $idempotencyKey)
            ->first();

        if ($existingOrder !== null) {
            return $this->withAggregateStatus(
                $this->resolveIdempotentOrder(
                    $existingOrder,
                    $payloadHash,
                    $legacyPayloadHash,
                ),
            );
        }

        $order = DB::transaction(function () use (
            $user,
            $data,
            $idempotencyKey,
            $payloadHash,
            $legacyPayloadHash,
        ): Order {
            $buyerBusiness = $this->resolveAuthorizedBuyerBusiness(
                $user,
                (string) $data['buyer_business_id'],
            );

            /*
             * firstOrCreate is intentionally before commercial validation.
             * If a concurrent retry already created this logical Order,
             * return that aggregate instead of re-validating later state.
             *
             * Any validation exception below rolls this new row back.
             */
            $order = $user->orders()->firstOrCreate(
                [
                    'idempotency_key' => $idempotencyKey,
                ],
                [
                    'buyer_business_id' => $buyerBusiness->id,
                    'buyer_business_name' => $buyerBusiness->name,
                    'idempotency_payload_hash' => $payloadHash,
                    'status' => 'pending',
                    'notes' => $data['notes'] ?? null,
                ],
            );

            if (! $order->wasRecentlyCreated) {
                return $this->resolveIdempotentOrder(
                    $order,
                    $payloadHash,
                    $legacyPayloadHash,
                );
            }

            $categoryIds = $this->marketScope->categoryIdsFor($user);

            $authoritativeItems = $this->resolveAuthoritativeItems(
                $data['items'],
                $categoryIds,
            );

            $recipientSuppliers = $this->resolveRecipientSuppliers(
                $data['supplier_ids'],
                $categoryIds,
                (string) $buyerBusiness->id,
            );

            $createdItems = collect();

            foreach ($authoritativeItems as $item) {
                $createdItems->push(
                    $order->items()->create($item),
                );
            }

            foreach ($recipientSuppliers as $supplier) {
                $recipient = $order->recipients()->create([
                    'supplier_id' => $supplier->id,
                    'supplier_name' => $supplier->name,
                ]);

                foreach ($createdItems as $orderItem) {
                    $recipient->items()->create([
                        'order_item_id' => $orderItem->id,
                    ]);
                }
            }

            return $order->refresh()->load(['items', 'recipients']);
        });

        return $this->withAggregateStatus($order);
    }

    private function resolveAuthorizedBuyerBusiness(
        User $user,
        string $businessId,
    ): Business {
        $membership = BusinessMembership::query()
            ->with('business')
            ->where('user_id', $user->id)
            ->where('business_id', $businessId)
            ->where('status', 'active')
            ->whereNull('left_at')
            ->whereHas('business', static function ($query): void {
                $query->where('businesses.status', 'active');
            })
            ->whereHas('roles', static function ($query): void {
                $query->whereIn('business_roles.code', ['owner', 'manager'])
                    ->where('business_roles.is_active', true);
            })
            ->first();

        if (
            $membership === null
            || $membership->business === null
            || $membership->business->status !== 'active'
            || trim((string) $membership->business->name) === ''
        ) {
            throw new AuthorizationException(
                'You are not authorized to place orders for this business.',
            );
        }

        return $membership->business;
    }

    private function withAggregateStatus(Order $order): Order
    {
        $order->setAttribute(
            'aggregate_status',
            $this->aggregateStatusResolver
                ->resolveCurrent($order)
                ->value,
        );

        return $order;
    }

    private function resolveIdempotentOrder(
        Order $order,
        string $payloadHash,
        ?string $legacyPayloadHash = null,
    ): Order {
        $storedHash = $order->idempotency_payload_hash;

        $matchesCanonical = is_string($storedHash) && hash_equals($storedHash, $payloadHash);
        $matchesLegacy = is_string($storedHash)
            && is_string($legacyPayloadHash)
            && hash_equals($storedHash, $legacyPayloadHash);

        if (! $matchesCanonical && ! $matchesLegacy) {
            throw new ConflictHttpException(
                'The Idempotency-Key was already used for a different order payload.',
            );
        }

        return $order->loadMissing(['items', 'recipients']);
    }

    /**
     * Resolve the current Product/Supplier state and build the immutable
     * historical snapshot stored in OrderItem.
     *
     * Products are locked while this aggregate is created so their
     * commercial state cannot change between validation and snapshot write.
     *
     * @param  array<int, array<string, mixed>>  $items
     * @return array<int, array<string, mixed>>
     */
    /**
     * Resolve businesses selected as recipients independently from the
     * historical supplier attached to each Product.
     *
     * @param  array<int, string>  $supplierIds
     * @param  list<string>  $categoryIds
     * @return Collection<int, Business>
     */
    private function resolveRecipientSuppliers(
        array $supplierIds,
        array $categoryIds,
        string $buyerBusinessId,
    ): Collection {
        $requestedIds = collect($supplierIds)
            ->map(static fn (mixed $id): string => trim((string) $id))
            ->unique()
            ->sort()
            ->values();

        if ($requestedIds->contains(static fn (string $id): bool => strcasecmp($id, $buyerBusinessId) === 0)) {
            throw ValidationException::withMessages([
                'supplier_ids' => [
                    'لا يمكن للنشاط التجاري إرسال طلب إلى نفسه.',
                ],
            ]);
        }

        $suppliers = Business::query()
            ->whereIn('id', $requestedIds)
            ->where('status', 'active')
            ->whereHas('categories', fn ($query) => $query->whereIn('business_categories.id', $categoryIds))
            ->whereHas('capabilities', function ($query): void {
                $query
                    ->where('business_capabilities.code', 'supplier')
                    ->whereNull('business_capabilities.retired_at')
                    ->whereNull(
                        'business_capability_assignments.disabled_at',
                    );
            })
            ->orderBy('id')
            ->lockForUpdate()
            ->get();

        if ($suppliers->count() !== $requestedIds->count()) {
            throw ValidationException::withMessages([
                'supplier_ids' => [
                    'One or more selected suppliers are not currently available.',
                ],
            ]);
        }

        return $suppliers;
    }

    private function resolveAuthoritativeItems(array $items, array $categoryIds): array
    {
        $productIds = collect($items)
            ->reject(
                fn (array $item): bool => $this->isManualItem($item),
            )
            ->pluck('product_id')
            ->unique()
            ->sort()
            ->values();

        $products = Product::query()
            ->with('supplier:id,name')
            ->whereIn('id', $productIds)
            ->orderBy('id')
            ->lockForUpdate()
            ->get()
            ->keyBy('id');

        $supplierIds = $products
            ->pluck('supplier_id')
            ->unique()
            ->sort()
            ->values();

        /*
         * Supplier eligibility is enforced server-side, not inferred from
         * supplier_id supplied by Flutter.
         */
        $validSupplierIds = Business::query()
            ->whereIn('id', $supplierIds)
            ->where('status', 'active')
            ->whereHas('categories', fn ($query) => $query->whereIn('business_categories.id', $categoryIds))
            ->whereHas('capabilities', function ($query): void {
                $query
                    ->where('business_capabilities.code', 'supplier')
                    ->whereNull('business_capabilities.retired_at')
                    ->whereNull(
                        'business_capability_assignments.disabled_at',
                    );
            })
            ->orderBy('id')
            ->lockForUpdate()
            ->pluck('id')
            ->flip();

        $resolved = [];

        foreach ($items as $index => $item) {
            if ($this->isManualItem($item)) {
                $resolved[] = $this->manualItemSnapshot($item);

                continue;
            }

            /** @var Product|null $product */
            $product = $products->get($item['product_id']);

            if ($product === null) {
                throw ValidationException::withMessages([
                    "items.$index.product_id" => [
                        'The selected product does not exist.',
                    ],
                ]);
            }

            if (
                ! $product->is_available
                || ! $validSupplierIds->has($product->supplier_id)
                || $product->supplier === null
            ) {
                throw ValidationException::withMessages([
                    "items.$index.product_id" => [
                        'The selected product is not currently available.',
                    ],
                ]);
            }

            /*
             * A supplier change changes the commercial meaning of the item.
             * Never silently substitute another supplier.
             */
            if (
                $product->supplier_id
                !== $item['expected_supplier_id']
            ) {
                throw new ConflictHttpException(
                    'The product supplier has changed. Refresh product data and retry.',
                );
            }

            /*
             * Product.price is the current pricing authority in this stage.
             * Compare in minor units to avoid direct floating-point equality.
             */
            if (
                $this->moneyInMinorUnits($product->price)
                !== $this->moneyInMinorUnits(
                    $item['expected_unit_price'],
                )
            ) {
                throw new ConflictHttpException(
                    'The product price has changed. Refresh product data and retry.',
                );
            }

            $resolved[] = [
                'item_type' => 'catalog',
                'product_id' => $product->id,
                'product_name' => $product->name,
                'unit_price' => $product->price,
                'quantity' => $item['quantity'],
                'supplier_id' => $product->supplier_id,
                'supplier_name' => $product->supplier->name,
                'image_url' => $product->image_url,
            ];
        }

        return $resolved;
    }

    /**
     * An item without item_type is a catalog item. This keeps the payload
     * of existing clients, and therefore their idempotency hash, unchanged.
     *
     * @param  array<string, mixed>  $item
     */
    private function isManualItem(array $item): bool
    {
        return ($item['item_type'] ?? 'catalog') === 'manual';
    }

    /**
     * Manual items are typed by the customer. They have no Product and no
     * source supplier, and the unit price is the customer's own value
     * because there is no server-side price authority for them.
     *
     * @param  array<string, mixed>  $item
     * @return array<string, mixed>
     */
    private function manualItemSnapshot(array $item): array
    {
        return [
            'item_type' => 'manual',
            'product_id' => null,
            'product_name' => $item['name'],
            'unit_price' => number_format(
                (float) $item['unit_price'],
                2,
                '.',
                '',
            ),
            'quantity' => $item['quantity'],
            'supplier_id' => null,
            'supplier_name' => null,
            'image_url' => null,
            'unit' => $item['unit'] ?? null,
            'note' => $item['note'] ?? null,
        ];
    }

    /**
     * Convert a two-decimal commercial price to integer minor units.
     */
    private function moneyInMinorUnits(mixed $value): int
    {
        return (int) round(((float) $value) * 100);
    }

    /**
     * Produce a canonical, order-independent hash for one logical create-order payload.
     *
     * @param  array<string, mixed>  $data
     */
    private function canonicalPayloadHash(array $data): string
    {
        $canonical = $data;

        if (isset($canonical['buyer_business_id'])) {
            $canonical['buyer_business_id'] = strtolower(trim((string) $canonical['buyer_business_id']));
        }

        if (isset($canonical['supplier_ids']) && is_array($canonical['supplier_ids'])) {
            $canonical['supplier_ids'] = collect($canonical['supplier_ids'])
                ->map(static fn (mixed $id): string => strtolower(trim((string) $id)))
                ->unique()
                ->sort()
                ->values()
                ->all();
        }

        if (isset($canonical['items']) && is_array($canonical['items'])) {
            $normalizedItems = array_map(
                function (mixed $item): mixed {
                    if (! is_array($item)) {
                        return $item;
                    }

                    foreach (['product_id', 'expected_supplier_id'] as $uuidField) {
                        if (isset($item[$uuidField]) && is_string($item[$uuidField])) {
                            $item[$uuidField] = strtolower(trim($item[$uuidField]));
                        }
                    }

                    foreach (['expected_unit_price', 'unit_price'] as $priceField) {
                        if (array_key_exists($priceField, $item) && $item[$priceField] !== null) {
                            $item[$priceField] = number_format((float) $item[$priceField], 2, '.', '');
                        }
                    }

                    if (array_key_exists('quantity', $item) && $item['quantity'] !== null) {
                        $item['quantity'] = (int) $item['quantity'];
                    }

                    return $this->normalizeForHash($item);
                },
                $canonical['items'],
            );

            usort(
                $normalizedItems,
                static fn (mixed $a, mixed $b): int => strcmp(
                    json_encode($a, JSON_THROW_ON_ERROR | JSON_PRESERVE_ZERO_FRACTION),
                    json_encode($b, JSON_THROW_ON_ERROR | JSON_PRESERVE_ZERO_FRACTION),
                ),
            );

            $canonical['items'] = $normalizedItems;
        }

        return $this->payloadHash($canonical);
    }

    /**
     * Produce a deterministic hash for one logical create-order payload.
     *
     * @param  array<string, mixed>  $data
     */
    private function payloadHash(array $data): string
    {
        return hash(
            'sha256',
            json_encode(
                $this->normalizeForHash($data),
                JSON_THROW_ON_ERROR | JSON_PRESERVE_ZERO_FRACTION,
            ),
        );
    }

    private function normalizeForHash(mixed $value): mixed
    {
        if (! is_array($value)) {
            return $value;
        }

        if (array_is_list($value)) {
            return array_map(
                fn (mixed $item): mixed => $this->normalizeForHash($item),
                $value,
            );
        }

        ksort($value);

        foreach ($value as $key => $item) {
            $value[$key] = $this->normalizeForHash($item);
        }

        return $value;
    }
}
