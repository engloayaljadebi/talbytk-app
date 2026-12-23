<?php

namespace Database\Seeders;

use App\Models\BusinessCategory;
use Illuminate\Database\Seeder;

final class BusinessCategorySeeder extends Seeder
{
    public function run(): void
    {
        $parents = [];

        $definitions = [
            // Legacy baseline sectors (preserved for existing assignments and tests)
            [
                'code' => 'phones_electronics',
                'name_ar' => 'الهواتف والإلكترونيات',
                'sort_order' => 1,
            ],
            [
                'code' => 'technology_computing',
                'name_ar' => 'التقنية والحاسوب',
                'sort_order' => 2,
            ],
            [
                'code' => 'energy_electrical',
                'name_ar' => 'الطاقة والكهرباء',
                'sort_order' => 3,
            ],
            [
                'code' => 'pharmacies',
                'name_ar' => 'الصيدليات',
                'sort_order' => 4,
            ],

            // Broad scalable sectors
            [
                'code' => 'phones_telecom',
                'name_ar' => 'قطاع الهواتف والاتصالات',
                'sort_order' => 10,
            ],
            [
                'code' => 'electronics_appliances',
                'name_ar' => 'قطاع الإلكترونيات والأجهزة الكهربائية',
                'sort_order' => 20,
            ],
            [
                'code' => 'food_beverages',
                'name_ar' => 'قطاع المواد الغذائية والمشروبات',
                'sort_order' => 30,
            ],
            [
                'code' => 'clothing_fashion',
                'name_ar' => 'قطاع الملابس والأزياء',
                'sort_order' => 40,
            ],
            [
                'code' => 'perfumes_cosmetics',
                'name_ar' => 'قطاع العطور ومستحضرات التجميل',
                'sort_order' => 50,
            ],
            [
                'code' => 'home_furniture',
                'name_ar' => 'قطاع الأدوات المنزلية والمفروشات',
                'sort_order' => 60,
            ],
            [
                'code' => 'building_construction',
                'name_ar' => 'قطاع مواد البناء والتشييد',
                'sort_order' => 70,
            ],
            [
                'code' => 'automotive_parts',
                'name_ar' => 'قطاع السيارات وقطع الغيار',
                'sort_order' => 80,
            ],
            [
                'code' => 'stationery_office',
                'name_ar' => 'قطاع القرطاسية والمستلزمات المكتبية',
                'sort_order' => 90,
            ],

            // Additional specialized sectors
            [
                'code' => 'medical_supplies',
                'name_ar' => 'القطاع الطبي والمستلزمات الطبية',
                'sort_order' => 100,
            ],
            [
                'code' => 'agriculture_supplies',
                'name_ar' => 'القطاع الزراعي والبذور والأسمدة',
                'sort_order' => 110,
            ],
            [
                'code' => 'livestock_feed',
                'name_ar' => 'قطاع المواشي والأعلاف',
                'sort_order' => 120,
            ],
            [
                'code' => 'toys_gifts',
                'name_ar' => 'قطاع الألعاب والهدايا',
                'sort_order' => 130,
            ],
            [
                'code' => 'sports_equipment',
                'name_ar' => 'قطاع الأدوات الرياضية',
                'sort_order' => 140,
            ],
            [
                'code' => 'baby_kids_supplies',
                'name_ar' => 'قطاع مستلزمات الأطفال',
                'sort_order' => 150,
            ],
            [
                'code' => 'jewelry_accessories',
                'name_ar' => 'قطاع المجوهرات والإكسسوارات',
                'sort_order' => 160,
            ],
            [
                'code' => 'industrial_equipment',
                'name_ar' => 'قطاع المعدات الصناعية',
                'sort_order' => 170,
            ],
            [
                'code' => 'restaurant_commercial_kitchen',
                'name_ar' => 'قطاع المطاعم ومستلزمات المطابخ التجارية',
                'sort_order' => 180,
            ],
            [
                'code' => 'packaging_supplies',
                'name_ar' => 'قطاع التعبئة والتغليف',
                'sort_order' => 190,
            ],
        ];

        foreach ($definitions as $definition) {
            $parents[$definition['code']] = BusinessCategory::query()
                ->firstOrCreate(
                    ['code' => $definition['code']],
                    [
                        'name_ar' => $definition['name_ar'],
                        'parent_id' => null,
                        'is_active' => true,
                        'sort_order' => $definition['sort_order'],
                    ]
                );
        }

        $leaves = [
            // Legacy leaves (preserved)
            ['code' => 'mobile_phones', 'name_ar' => 'الهواتف', 'parent' => 'phones_electronics', 'sort_order' => 1],
            ['code' => 'mobile_accessories', 'name_ar' => 'ملحقات الجوال', 'parent' => 'phones_electronics', 'sort_order' => 2],
            ['code' => 'computers', 'name_ar' => 'أجهزة الحاسوب', 'parent' => 'technology_computing', 'sort_order' => 1],
            ['code' => 'it_services', 'name_ar' => 'خدمات تقنية المعلومات', 'parent' => 'technology_computing', 'sort_order' => 2],
            ['code' => 'solar_energy', 'name_ar' => 'الطاقة الشمسية', 'parent' => 'energy_electrical', 'sort_order' => 1],
            ['code' => 'batteries_inverters', 'name_ar' => 'البطاريات والإنفرترات', 'parent' => 'energy_electrical', 'sort_order' => 2],

            // 1. قطاع الهواتف والاتصالات
            ['code' => 'smartphones_mobiles', 'name_ar' => 'الهواتف الذكية والجوالات', 'parent' => 'phones_telecom', 'sort_order' => 1],
            ['code' => 'tablets', 'name_ar' => 'الأجهزة اللوحية', 'parent' => 'phones_telecom', 'sort_order' => 2],
            ['code' => 'phone_accessories', 'name_ar' => 'إكسسوارات الهواتف', 'parent' => 'phones_telecom', 'sort_order' => 3],
            ['code' => 'phone_spare_parts', 'name_ar' => 'قطع غيار الهواتف', 'parent' => 'phones_telecom', 'sort_order' => 4],
            ['code' => 'phone_maintenance', 'name_ar' => 'صيانة الهواتف', 'parent' => 'phones_telecom', 'sort_order' => 5],
            ['code' => 'networking_telecom_devices', 'name_ar' => 'أجهزة الشبكات والاتصالات', 'parent' => 'phones_telecom', 'sort_order' => 6],

            // 2. قطاع الإلكترونيات والأجهزة الكهربائية
            ['code' => 'home_appliances', 'name_ar' => 'الأجهزة المنزلية', 'parent' => 'electronics_appliances', 'sort_order' => 1],
            ['code' => 'tvs_monitors', 'name_ar' => 'التلفزيونات والشاشات', 'parent' => 'electronics_appliances', 'sort_order' => 2],
            ['code' => 'desktop_computers', 'name_ar' => 'أجهزة الكمبيوتر', 'parent' => 'electronics_appliances', 'sort_order' => 3],
            ['code' => 'laptops_accessories', 'name_ar' => 'اللابتوبات وملحقاتها', 'parent' => 'electronics_appliances', 'sort_order' => 4],
            ['code' => 'cameras_surveillance', 'name_ar' => 'الكاميرات وأنظمة المراقبة', 'parent' => 'electronics_appliances', 'sort_order' => 5],
            ['code' => 'audio_speakers', 'name_ar' => 'أجهزة الصوت والسماعات', 'parent' => 'electronics_appliances', 'sort_order' => 6],
            ['code' => 'power_solar_supplies', 'name_ar' => 'مستلزمات الطاقة والطاقة الشمسية', 'parent' => 'electronics_appliances', 'sort_order' => 7],

            // 3. قطاع المواد الغذائية والمشروبات
            ['code' => 'basic_groceries', 'name_ar' => 'المواد الغذائية الأساسية', 'parent' => 'food_beverages', 'sort_order' => 1],
            ['code' => 'canned_preserved_foods', 'name_ar' => 'المعلبات والمحفوظات', 'parent' => 'food_beverages', 'sort_order' => 2],
            ['code' => 'drinks_juices', 'name_ar' => 'المشروبات والعصائر', 'parent' => 'food_beverages', 'sort_order' => 3],
            ['code' => 'sweets_chocolates', 'name_ar' => 'الحلويات والشوكولاتة', 'parent' => 'food_beverages', 'sort_order' => 4],
            ['code' => 'dairy_products', 'name_ar' => 'منتجات الألبان', 'parent' => 'food_beverages', 'sort_order' => 5],
            ['code' => 'spices_seasonings', 'name_ar' => 'البهارات والتوابل', 'parent' => 'food_beverages', 'sort_order' => 6],
            ['code' => 'nuts_legumes', 'name_ar' => 'المكسرات والبقوليات', 'parent' => 'food_beverages', 'sort_order' => 7],

            // 4. قطاع الملابس والأزياء
            ['code' => 'mens_clothing', 'name_ar' => 'الملابس الرجالية', 'parent' => 'clothing_fashion', 'sort_order' => 1],
            ['code' => 'womens_clothing', 'name_ar' => 'الملابس النسائية', 'parent' => 'clothing_fashion', 'sort_order' => 2],
            ['code' => 'kids_clothing', 'name_ar' => 'ملابس الأطفال', 'parent' => 'clothing_fashion', 'sort_order' => 3],
            ['code' => 'shoes_footwear', 'name_ar' => 'الأحذية', 'parent' => 'clothing_fashion', 'sort_order' => 4],
            ['code' => 'bags_wallets', 'name_ar' => 'الحقائب والمحافظ', 'parent' => 'clothing_fashion', 'sort_order' => 5],
            ['code' => 'fabrics_textiles', 'name_ar' => 'الأقمشة والمنسوجات', 'parent' => 'clothing_fashion', 'sort_order' => 6],
            ['code' => 'sportswear', 'name_ar' => 'الملابس الرياضية', 'parent' => 'clothing_fashion', 'sort_order' => 7],

            // 5. قطاع العطور ومستحضرات التجميل
            ['code' => 'perfumes', 'name_ar' => 'العطور', 'parent' => 'perfumes_cosmetics', 'sort_order' => 1],
            ['code' => 'cosmetics', 'name_ar' => 'مستحضرات التجميل', 'parent' => 'perfumes_cosmetics', 'sort_order' => 2],
            ['code' => 'skincare', 'name_ar' => 'العناية بالبشرة', 'parent' => 'perfumes_cosmetics', 'sort_order' => 3],
            ['code' => 'haircare', 'name_ar' => 'العناية بالشعر', 'parent' => 'perfumes_cosmetics', 'sort_order' => 4],
            ['code' => 'beauty_tools', 'name_ar' => 'أدوات التجميل', 'parent' => 'perfumes_cosmetics', 'sort_order' => 5],
            ['code' => 'personal_hygiene', 'name_ar' => 'منتجات النظافة الشخصية', 'parent' => 'perfumes_cosmetics', 'sort_order' => 6],

            // 6. قطاع الأدوات المنزلية والمفروشات
            ['code' => 'kitchen_tools', 'name_ar' => 'أدوات المطبخ', 'parent' => 'home_furniture', 'sort_order' => 1],
            ['code' => 'housewares', 'name_ar' => 'الأواني المنزلية', 'parent' => 'home_furniture', 'sort_order' => 2],
            ['code' => 'bedding_linens', 'name_ar' => 'المفروشات', 'parent' => 'home_furniture', 'sort_order' => 3],
            ['code' => 'furniture', 'name_ar' => 'الأثاث', 'parent' => 'home_furniture', 'sort_order' => 4],
            ['code' => 'home_decor', 'name_ar' => 'الديكورات', 'parent' => 'home_furniture', 'sort_order' => 5],
            ['code' => 'cleaning_supplies', 'name_ar' => 'مستلزمات التنظيف', 'parent' => 'home_furniture', 'sort_order' => 6],
            ['code' => 'plastic_tools', 'name_ar' => 'الأدوات البلاستيكية', 'parent' => 'home_furniture', 'sort_order' => 7],

            // 7. قطاع مواد البناء والتشييد
            ['code' => 'cement_building_materials', 'name_ar' => 'الإسمنت ومواد البناء', 'parent' => 'building_construction', 'sort_order' => 1],
            ['code' => 'iron_metals', 'name_ar' => 'الحديد والمعادن', 'parent' => 'building_construction', 'sort_order' => 2],
            ['code' => 'sanitary_ware', 'name_ar' => 'الأدوات الصحية', 'parent' => 'building_construction', 'sort_order' => 3],
            ['code' => 'electrical_lighting', 'name_ar' => 'الكهرباء والإنارة', 'parent' => 'building_construction', 'sort_order' => 4],
            ['code' => 'paints_coatings', 'name_ar' => 'الدهانات', 'parent' => 'building_construction', 'sort_order' => 5],
            ['code' => 'ceramics_tiles', 'name_ar' => 'السيراميك والبلاط', 'parent' => 'building_construction', 'sort_order' => 6],
            ['code' => 'tools_hardware', 'name_ar' => 'الأدوات والمعدات', 'parent' => 'building_construction', 'sort_order' => 7],

            // 8. قطاع السيارات وقطع الغيار
            ['code' => 'auto_spare_parts', 'name_ar' => 'قطع غيار السيارات', 'parent' => 'automotive_parts', 'sort_order' => 1],
            ['code' => 'oils_lubricants', 'name_ar' => 'زيوت ومواد التشحيم', 'parent' => 'automotive_parts', 'sort_order' => 2],
            ['code' => 'tires_batteries', 'name_ar' => 'الإطارات والبطاريات', 'parent' => 'automotive_parts', 'sort_order' => 3],
            ['code' => 'car_accessories', 'name_ar' => 'إكسسوارات السيارات', 'parent' => 'automotive_parts', 'sort_order' => 4],
            ['code' => 'motorcycle_supplies', 'name_ar' => 'مستلزمات الدراجات النارية', 'parent' => 'automotive_parts', 'sort_order' => 5],
            ['code' => 'maintenance_equipment', 'name_ar' => 'معدات الصيانة', 'parent' => 'automotive_parts', 'sort_order' => 6],

            // 9. قطاع القرطاسية والمستلزمات المكتبية
            ['code' => 'school_supplies', 'name_ar' => 'الأدوات المدرسية', 'parent' => 'stationery_office', 'sort_order' => 1],
            ['code' => 'stationery', 'name_ar' => 'القرطاسية', 'parent' => 'stationery_office', 'sort_order' => 2],
            ['code' => 'office_supplies', 'name_ar' => 'مستلزمات المكاتب', 'parent' => 'stationery_office', 'sort_order' => 3],
            ['code' => 'printers_inks', 'name_ar' => 'الطابعات وأحبارها', 'parent' => 'stationery_office', 'sort_order' => 4],
            ['code' => 'printing_packaging_supplies', 'name_ar' => 'مستلزمات الطباعة والتغليف', 'parent' => 'stationery_office', 'sort_order' => 5],
        ];

        foreach ($leaves as $leaf) {
            BusinessCategory::query()->firstOrCreate(
                ['code' => $leaf['code']],
                [
                    'name_ar' => $leaf['name_ar'],
                    'parent_id' => $parents[$leaf['parent']]->id,
                    'is_active' => true,
                    'sort_order' => $leaf['sort_order'],
                ]
            );
        }
    }
}
