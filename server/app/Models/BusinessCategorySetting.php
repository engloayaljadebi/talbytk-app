<?php

declare(strict_types=1);

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

#[Fillable([
    'business_category_id',
    'setting_key',
    'value_json',
    'updated_by_user_id',
])]
class BusinessCategorySetting extends Model
{
    use HasUuids;

    protected $table = 'business_category_settings';

    public function businessCategory(): BelongsTo
    {
        return $this->belongsTo(BusinessCategory::class, 'business_category_id');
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
