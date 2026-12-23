<?php

declare(strict_types=1);

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

#[Fillable([
    'key',
    'value_json',
    'value_type',
    'is_overridable_by_category',
    'is_overridable_by_business',
    'description',
    'updated_by_user_id',
])]
class PlatformSetting extends Model
{
    use HasUuids;

    protected $table = 'platform_settings';

    public function updatedBy(): BelongsTo
    {
        return $this->belongsTo(User::class, 'updated_by_user_id');
    }

    public function categoryOverrides(): HasMany
    {
        return $this->hasMany(BusinessCategorySetting::class, 'setting_key', 'key');
    }

    public function businessOverrides(): HasMany
    {
        return $this->hasMany(BusinessSetting::class, 'setting_key', 'key');
    }

    protected function casts(): array
    {
        return [
            'value_json' => 'array',
            'is_overridable_by_category' => 'boolean',
            'is_overridable_by_business' => 'boolean',
        ];
    }
}
