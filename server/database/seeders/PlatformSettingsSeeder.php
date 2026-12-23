<?php

declare(strict_types=1);

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

final class PlatformSettingsSeeder extends Seeder
{
    public function run(): void
    {
        $now = now();

        $settings = [
            [
                'key' => 'catalog.products.allow_custom_brand',
                'value_json' => json_encode(true, JSON_THROW_ON_ERROR),
                'value_type' => 'boolean',
                'is_overridable_by_category' => true,
                'is_overridable_by_business' => false,
                'description' => 'السماح بإدخال اسم علامة تجارية حر عند إضافة منتج.',
            ],
            [
                'key' => 'catalog.products.max_images',
                'value_json' => json_encode(5, JSON_THROW_ON_ERROR),
                'value_type' => 'integer',
                'is_overridable_by_category' => true,
                'is_overridable_by_business' => true,
                'description' => 'الحد الأقصى لصور المنتج الواحد.',
            ],
            [
                'key' => 'catalog.products.require_product_category',
                'value_json' => json_encode(false, JSON_THROW_ON_ERROR),
                'value_type' => 'boolean',
                'is_overridable_by_category' => true,
                'is_overridable_by_business' => false,
                'description' => 'إلزام ربط المنتجات الجديدة بفئة منتج من نفس قطاع النشاط.',
            ],
            [
                'key' => 'catalog.products.enable_variants',
                'value_json' => json_encode(false, JSON_THROW_ON_ERROR),
                'value_type' => 'boolean',
                'is_overridable_by_category' => true,
                'is_overridable_by_business' => true,
                'description' => 'تفعيل خيارات وخصائص المنتجات الديناميكية داخل القطاع.',
            ],
            [
                'key' => 'orders.default_currency',
                'value_json' => json_encode('YER', JSON_THROW_ON_ERROR),
                'value_type' => 'string',
                'is_overridable_by_category' => false,
                'is_overridable_by_business' => false,
                'description' => 'العملة الافتراضية على مستوى المنصة.',
            ],
        ];

        // Strictly idempotent: insertOrIgnore never overwrites admin-modified values.
        foreach ($settings as $setting) {
            DB::table('platform_settings')->insertOrIgnore([
                ...$setting,
                'created_at' => $now,
                'updated_at' => $now,
            ]);
        }
    }
}
