<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

#[Fillable([
    'user_id',
    'buyer_business_id',
    'buyer_business_name',
    'idempotency_key',
    'idempotency_payload_hash',
    'status',
    'version',
    'notes',
])]
class Order extends Model
{
    use HasUuids;

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    public function buyerBusiness(): BelongsTo
    {
        return $this->belongsTo(Business::class, 'buyer_business_id');
    }

    public function items(): HasMany
    {
        return $this->hasMany(OrderItem::class);
    }

    public function recipients(): HasMany
    {
        return $this->hasMany(OrderRecipient::class);
    }

    protected function casts(): array
    {
        return [
            'version' => 'integer',
        ];
    }
}
