<?php

declare(strict_types=1);

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

#[Fillable([
    'business_id',
    'setting_key',
    'value_json',
    'updated_by_user_id',
])]
class BusinessSetting extends Model
{
    use HasUuids;

    protected $table = 'business_settings';

    public function business(): BelongsTo
    {
        return $this->belongsTo(Business::class, 'business_id');
    }

    public function definition(): BelongsTo
    {
        return $this->belongsTo(PlatformSetting::class, 'setting_key', 'key');
    }

    public function updatedBy(): BelongsTo
    {
        return $this->belongsTo(User::class, 'updated_by_user_id');
    }

    protected function casts(): array
    {
        return [
            'value_json' => 'array',
        ];
    }
}
