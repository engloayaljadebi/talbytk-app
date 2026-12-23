<?php

declare(strict_types=1);

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use LogicException;

#[Fillable([
    'actor_user_id',
    'actor_type',
    'acting_on_behalf_of_business_id',
    'action',
    'target_type',
    'target_id',
    'outcome',
    'reason',
    'changes',
    'request_id',
    'ip_address',
    'user_agent',
    'created_at',
])]
class AuditLog extends Model
{
    use HasUuids;

    public $timestamps = false;

    public function actor(): BelongsTo
    {
        return $this->belongsTo(User::class, 'actor_user_id');
    }

    public function business(): BelongsTo
    {
        return $this->belongsTo(Business::class, 'acting_on_behalf_of_business_id');
    }

    protected static function booted(): void
    {
        static::updating(static function (): never {
            throw new LogicException('AuditLog records are append-only and cannot be updated.');
        });

        static::deleting(static function (): never {
            throw new LogicException('AuditLog records are append-only and cannot be deleted.');
        });
    }

    protected function casts(): array
    {
        return [
            'changes' => 'array',
            'created_at' => 'datetime',
        ];
    }
}
