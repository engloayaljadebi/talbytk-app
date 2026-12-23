<?php

declare(strict_types=1);

namespace App\Services\Platform;

use App\Models\Business;
use App\Models\BusinessCategory;
use App\Models\BusinessCategorySetting;
use App\Models\BusinessSetting;
use App\Models\PlatformSetting;
use Illuminate\Validation\ValidationException;

/**
 * Resolves effective settings across the 3-level hierarchy:
 *   Platform default -> BusinessCategory chain (root .. child) -> Business override
 *
 * Uses strict row-presence checks so falsy values (false, 0, '', [], null) are
 * never mistaken for a missing override.
 */
final class EffectiveSettingsResolver
{
    /**
     * @return array{
     *     key: string,
     *     value: mixed,
     *     value_type: string,
     *     source: 'platform'|'business_category'|'business',
     *     source_id: ?string,
     *     is_overridden: bool
     * }
     */
    public function resolve(string $key, ?BusinessCategory $category = null, ?Business $business = null): array
    {
        $definition = PlatformSetting::query()->where('key', $key)->first();

        if ($definition === null) {
            throw ValidationException::withMessages([
                'setting_key' => "الإعداد غير معرف على مستوى المنصة: {$key}",
            ]);
        }

        $value = $definition->value_json;
        $source = 'platform';
        $sourceId = (string) $definition->id;
        $isOverridden = false;

        $resolvedCategory = $category;
        if ($resolvedCategory === null && $business !== null) {
            $resolvedCategory = $business->categories()->first();
        }

        if ($definition->is_overridable_by_category && $resolvedCategory !== null) {
            $chainIds = $this->categoryChainFromRoot($resolvedCategory);

            if ($chainIds !== []) {
                $overrides = BusinessCategorySetting::query()
                    ->where('setting_key', $key)
                    ->whereIn('business_category_id', $chainIds)
                    ->get()
                    ->keyBy('business_category_id');

                foreach ($chainIds as $categoryId) {
                    $override = $overrides->get($categoryId);
                    if ($override !== null) {
                        $value = $override->value_json;
                        $source = 'business_category';
                        $sourceId = (string) $categoryId;
                        $isOverridden = true;
                    }
                }
            }
        }

        if ($definition->is_overridable_by_business && $business !== null) {
            $bizOverride = BusinessSetting::query()
                ->where('business_id', $business->id)
                ->where('setting_key', $key)
                ->first();

            if ($bizOverride !== null) {
                $value = $bizOverride->value_json;
                $source = 'business';
                $sourceId = (string) $business->id;
                $isOverridden = true;
            }
        }

        return [
            'key' => $definition->key,
            'value' => $value,
            'value_type' => $definition->value_type,
            'source' => $source,
            'source_id' => $sourceId,
            'is_overridden' => $isOverridden,
        ];
    }

    /**
     * Returns ancestor IDs ordered from root -> ... -> leaf category (cycle-safe).
     *
     * @return list<string>
     */
    private function categoryChainFromRoot(BusinessCategory $leaf): array
    {
        $ids = [];
        $visited = [];
        $currentId = (string) $leaf->id;

        while ($currentId !== '' && ! isset($visited[$currentId])) {
            $visited[$currentId] = true;
            $row = BusinessCategory::query()
                ->whereKey($currentId)
                ->first(['id', 'parent_id']);

            if ($row === null) {
                break;
            }

            $ids[] = (string) $row->id;
            $currentId = $row->parent_id !== null ? (string) $row->parent_id : '';
        }

        return array_reverse($ids);
    }
}
