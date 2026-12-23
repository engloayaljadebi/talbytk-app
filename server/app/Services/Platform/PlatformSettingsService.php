<?php

declare(strict_types=1);

namespace App\Services\Platform;

use App\Models\Business;
use App\Models\BusinessCategory;
use App\Models\BusinessCategorySetting;
use App\Models\BusinessSetting;
use App\Models\PlatformSetting;
use App\Models\User;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;
use Throwable;

/**
 * Manages Platform, BusinessCategory, and Business settings with strict type
 * validation, overridability enforcement, row locks, and append-only auditing.
 */
final class PlatformSettingsService
{
    public function __construct(
        private readonly PlatformPermissionResolver $permissions,
        private readonly AdminAuditLogService $audit,
    ) {}

    public function updatePlatformSetting(
        User $actor,
        string $key,
        mixed $value,
        ?bool $overridableByCategory = null,
        ?bool $overridableByBusiness = null,
        ?string $reason = null,
    ): PlatformSetting {
        return $this->runAudited(
            $actor,
            'manage_platform_settings',
            'platform_setting.updated',
            PlatformSetting::class,
            $key,
            null,
            function () use ($actor, $key, $value, $overridableByCategory, $overridableByBusiness, $reason): PlatformSetting {
                $setting = PlatformSetting::query()
                    ->where('key', $key)
                    ->lockForUpdate()
                    ->firstOrFail();

                $this->assertValueMatchesType($setting->value_type, $value);

                $before = $setting->only([
                    'key',
                    'value_json',
                    'is_overridable_by_category',
                    'is_overridable_by_business',
                ]);

                $setting->value_json = $value;
                if ($overridableByCategory !== null) {
                    $setting->is_overridable_by_category = $overridableByCategory;
                }
                if ($overridableByBusiness !== null) {
                    $setting->is_overridable_by_business = $overridableByBusiness;
                }
                $setting->updated_by_user_id = $actor->id;
                $setting->save();

                $this->audit->record(
                    actor: $actor,
                    action: 'platform_setting.updated',
                    targetType: PlatformSetting::class,
                    targetId: (string) $setting->id,
                    outcome: 'succeeded',
                    reason: $reason,
                    changes: [
                        'before' => $before,
                        'after' => $setting->only([
                            'key',
                            'value_json',
                            'is_overridable_by_category',
                            'is_overridable_by_business',
                        ]),
                    ],
                    allowedKeys: ['key', 'value_json', 'is_overridable_by_category', 'is_overridable_by_business'],
                );

                return $setting->refresh();
            },
        );
    }

    public function setCategoryOverride(
        User $actor,
        BusinessCategory $category,
        string $key,
        mixed $value,
        ?string $reason = null,
    ): BusinessCategorySetting {
        return $this->runAudited(
            $actor,
            'manage_product_catalog_schema',
            'business_category_setting.upserted',
            BusinessCategorySetting::class,
            (string) $category->id,
            null,
            function () use ($actor, $category, $key, $value, $reason): BusinessCategorySetting {
                $definition = PlatformSetting::query()
                    ->where('key', $key)
                    ->lockForUpdate()
                    ->firstOrFail();

                if (! $definition->is_overridable_by_category) {
                    throw ValidationException::withMessages([
                        'setting_key' => "لا يُسمح بتخصيص الإعداد ({$key}) على مستوى فئة النشاط.",
                    ]);
                }

                $this->assertValueMatchesType($definition->value_type, $value);

                $lockedCategory = BusinessCategory::query()
                    ->whereKey($category->id)
                    ->lockForUpdate()
                    ->firstOrFail();

                $existing = BusinessCategorySetting::query()
                    ->where('business_category_id', $lockedCategory->id)
                    ->where('setting_key', $key)
                    ->lockForUpdate()
                    ->first();

                $before = $existing?->only(['setting_key', 'value_json']);

                if ($existing !== null) {
                    $existing->value_json = $value;
                    $existing->updated_by_user_id = $actor->id;
                    $existing->save();
                    $record = $existing;
                } else {
                    $record = BusinessCategorySetting::query()->create([
                        'business_category_id' => $lockedCategory->id,
                        'setting_key' => $key,
                        'value_json' => $value,
                        'updated_by_user_id' => $actor->id,
                    ]);
                }

                $this->audit->record(
                    actor: $actor,
                    action: 'business_category_setting.upserted',
                    targetType: BusinessCategorySetting::class,
                    targetId: (string) $record->id,
                    outcome: 'succeeded',
                    reason: $reason,
                    changes: ['before' => $before, 'after' => $record->only(['setting_key', 'value_json'])],
                    allowedKeys: ['setting_key', 'value_json'],
                );

                return $record->refresh();
            },
        );
    }

    public function removeCategoryOverride(
        User $actor,
        BusinessCategory $category,
        string $key,
        ?string $reason = null,
    ): void {
        $this->runAudited(
            $actor,
            'manage_product_catalog_schema',
            'business_category_setting.deleted',
            BusinessCategorySetting::class,
            (string) $category->id,
            null,
            function () use ($actor, $category, $key, $reason): void {
                $existing = BusinessCategorySetting::query()
                    ->where('business_category_id', $category->id)
                    ->where('setting_key', $key)
                    ->lockForUpdate()
                    ->first();

                if ($existing === null) {
                    return;
                }

                $before = $existing->only(['setting_key', 'value_json']);
                $id = (string) $existing->id;
                $existing->delete();

                $this->audit->record(
                    actor: $actor,
                    action: 'business_category_setting.deleted',
                    targetType: BusinessCategorySetting::class,
                    targetId: $id,
                    outcome: 'succeeded',
                    reason: $reason,
                    changes: ['before' => $before],
                    allowedKeys: ['setting_key', 'value_json'],
                );
            },
        );
    }

    public function setBusinessOverride(
        User $actor,
        Business $business,
        string $key,
        mixed $value,
        ?string $reason = null,
    ): BusinessSetting {
        return $this->runAudited(
            $actor,
            'manage_businesses',
            'business_setting.upserted',
            BusinessSetting::class,
            (string) $business->id,
            (string) $business->id,
            function () use ($actor, $business, $key, $value, $reason): BusinessSetting {
                $definition = PlatformSetting::query()
                    ->where('key', $key)
                    ->lockForUpdate()
                    ->firstOrFail();

                if (! $definition->is_overridable_by_business) {
                    throw ValidationException::withMessages([
                        'setting_key' => "لا يُسمح بتخصيص الإعداد ({$key}) على مستوى النشاط التجاري.",
                    ]);
                }

                $this->assertValueMatchesType($definition->value_type, $value);

                $lockedBusiness = Business::query()
                    ->whereKey($business->id)
                    ->lockForUpdate()
                    ->firstOrFail();

                $existing = BusinessSetting::query()
                    ->where('business_id', $lockedBusiness->id)
                    ->where('setting_key', $key)
                    ->lockForUpdate()
                    ->first();

                $before = $existing?->only(['setting_key', 'value_json']);

                if ($existing !== null) {
                    $existing->value_json = $value;
                    $existing->updated_by_user_id = $actor->id;
                    $existing->save();
                    $record = $existing;
                } else {
                    $record = BusinessSetting::query()->create([
                        'business_id' => $lockedBusiness->id,
                        'setting_key' => $key,
                        'value_json' => $value,
                        'updated_by_user_id' => $actor->id,
                    ]);
                }

                $this->audit->record(
                    actor: $actor,
                    action: 'business_setting.upserted',
                    targetType: BusinessSetting::class,
                    targetId: (string) $record->id,
                    outcome: 'succeeded',
                    reason: $reason,
                    changes: ['before' => $before, 'after' => $record->only(['setting_key', 'value_json'])],
                    allowedKeys: ['setting_key', 'value_json'],
                    businessId: (string) $lockedBusiness->id,
                );

                return $record->refresh();
            },
        );
    }

    public function removeBusinessOverride(
        User $actor,
        Business $business,
        string $key,
        ?string $reason = null,
    ): void {
        $this->runAudited(
            $actor,
            'manage_businesses',
            'business_setting.deleted',
            BusinessSetting::class,
            (string) $business->id,
            (string) $business->id,
            function () use ($actor, $business, $key, $reason): void {
                $existing = BusinessSetting::query()
                    ->where('business_id', $business->id)
                    ->where('setting_key', $key)
                    ->lockForUpdate()
                    ->first();

                if ($existing === null) {
                    return;
                }

                $before = $existing->only(['setting_key', 'value_json']);
                $id = (string) $existing->id;
                $existing->delete();

                $this->audit->record(
                    actor: $actor,
                    action: 'business_setting.deleted',
                    targetType: BusinessSetting::class,
                    targetId: $id,
                    outcome: 'succeeded',
                    reason: $reason,
                    changes: ['before' => $before],
                    allowedKeys: ['setting_key', 'value_json'],
                    businessId: (string) $business->id,
                );
            },
        );
    }

    public function assertValueMatchesType(string $valueType, mixed $value): void
    {
        $valid = match ($valueType) {
            'boolean' => is_bool($value),
            'integer' => is_int($value),
            'decimal' => is_int($value) || is_float($value),
            'string' => is_string($value),
            'array' => is_array($value) && array_is_list($value),
            'object' => is_array($value) && ($value === [] || ! array_is_list($value)),
            default => false,
        };

        if (! $valid) {
            throw ValidationException::withMessages([
                'value_json' => "قيمة الإعداد لا تطابق النوع المطلوب ({$valueType}).",
            ]);
        }
    }

    /**
     * @template T
     *
     * @param  callable(): T  $callback
     * @return T
     */
    private function runAudited(
        User $actor,
        string $permission,
        string $action,
        string $targetType,
        ?string $targetId,
        ?string $businessId,
        callable $callback,
    ): mixed {
        try {
            return DB::transaction(function () use ($actor, $permission, $callback): mixed {
                if (! $this->permissions->hasPermission($actor, $permission)) {
                    throw new AuthorizationException("Missing required platform permission: {$permission}");
                }

                return $callback();
            }, 3);
        } catch (AuthorizationException $exception) {
            $this->audit->recordOutsideTransaction(
                $actor,
                $action,
                $targetType,
                $targetId,
                'denied',
                $exception->getMessage(),
                businessId: $businessId,
            );
            throw $exception;
        } catch (Throwable $exception) {
            $this->audit->recordOutsideTransaction(
                $actor,
                $action,
                $targetType,
                $targetId,
                'failed',
                $exception->getMessage(),
                businessId: $businessId,
            );
            throw $exception;
        }
    }
}
