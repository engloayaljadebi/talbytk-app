<?php

declare(strict_types=1);

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;

#[Fillable([
    'code',
    'group_code',
    'name_ar',
    'is_sensitive',
])]
class PlatformPermission extends Model
{
    public $incrementing = false;

    protected $primaryKey = 'code';

    protected $keyType = 'string';

    public function roles(): BelongsToMany
    {
        return $this->belongsToMany(
            PlatformRole::class,
            'platform_role_permissions',
            'permission_code',
            'role_code',
            'code',
            'code',
        )->withPivot('created_at');
    }

    public function grants(): HasMany
    {
        return $this->hasMany(PlatformPermissionGrant::class, 'permission_code', 'code');
    }

    protected function casts(): array
    {
        return [
            'is_sensitive' => 'boolean',
        ];
    }
}
