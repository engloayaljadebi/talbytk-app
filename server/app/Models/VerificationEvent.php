<?php

declare(strict_types=1);

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use LogicException;

#[Fillable([
    'verification_id',
    'actor_user_id',
    'from_status',
    'to_status',
    'note',
    'created_at',
])]
class VerificationEvent extends Model
{
    use HasUuids;

    public $timestamps = false;

    public function verification(): BelongsTo
    {
        return $this->belongsTo(Verification::class);
    }

    public function actor(): BelongsTo
    {
        return $this->belongsTo(User::class, 'actor_user_id');
    }

    protected static function booted(): void
    {
        static::updating(static function (): never {
            throw new LogicException('VerificationEvent records are append-only and cannot be updated.');
        });

        static::deleting(static function (): never {
            throw new LogicException('VerificationEvent records are append-only and cannot be deleted.');
        });
    }

    protected function casts(): array
    {
        return [
            'created_at' => 'datetime',
        ];
    }
}
