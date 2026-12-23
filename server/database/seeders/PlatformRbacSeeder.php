<?php

declare(strict_types=1);

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

final class PlatformRbacSeeder extends Seeder
{
    public function run(): void
    {
        $now = now();

        $roles = [
            [
                'code' => 'platform_super_admin',
                'name_ar' => 'مدير المنصة الأعلى',
                'description' => 'صلاحيات كاملة لإدارة المنصة والأدوار والتدقيق والوثائق الخاصة.',
                'is_system' => true,
                'is_active' => true,
            ],
            [
                'code' => 'platform_admin',
                'name_ar' => 'مدير منصة',
                'description' => 'الإدارة اليومية للمستخدمين والأنشطة والمنتجات والطلبات والاعتمادات.',
                'is_system' => true,
                'is_active' => true,
            ],
            [
                'code' => 'platform_supervisor',
                'name_ar' => 'مشرف منصة',
                'description' => 'مراجعة ومتابعة تشغيلية وفق الصلاحيات المسندة.',
                'is_system' => true,
                'is_active' => true,
            ],
        ];

        foreach ($roles as $role) {
            DB::table('platform_roles')->insertOrIgnore([
                'code' => $role['code'],
                'name_ar' => $role['name_ar'],
                'description' => $role['description'],
                'is_system' => $role['is_system'],
                'is_active' => $role['is_active'],
                'created_at' => $now,
                'updated_at' => $now,
            ]);
        }

        $permissions = [
            ['code' => 'access_platform_panel', 'group_code' => 'panel', 'name_ar' => 'الدخول إلى لوحة الإدارة', 'is_sensitive' => false],
            ['code' => 'view_users', 'group_code' => 'users', 'name_ar' => 'عرض المستخدمين', 'is_sensitive' => false],
            ['code' => 'manage_users', 'group_code' => 'users', 'name_ar' => 'إدارة المستخدمين', 'is_sensitive' => false],
            ['code' => 'suspend_users', 'group_code' => 'users', 'name_ar' => 'إيقاف وتفعيل المستخدمين', 'is_sensitive' => true],
            ['code' => 'view_businesses', 'group_code' => 'businesses', 'name_ar' => 'عرض الأنشطة التجارية', 'is_sensitive' => false],
            ['code' => 'manage_businesses', 'group_code' => 'businesses', 'name_ar' => 'إدارة الأنشطة التجارية', 'is_sensitive' => false],
            ['code' => 'manage_business_locations', 'group_code' => 'businesses', 'name_ar' => 'إدارة مواقع الأنشطة', 'is_sensitive' => false],
            ['code' => 'manage_business_memberships', 'group_code' => 'businesses', 'name_ar' => 'إدارة عضويات الأنشطة', 'is_sensitive' => true],
            ['code' => 'manage_business_categories', 'group_code' => 'categories', 'name_ar' => 'إدارة فئات الأنشطة', 'is_sensitive' => false],
            ['code' => 'view_verifications', 'group_code' => 'verifications', 'name_ar' => 'عرض طلبات الاعتماد', 'is_sensitive' => false],
            ['code' => 'review_supplier_approvals', 'group_code' => 'verifications', 'name_ar' => 'مراجعة اعتماد الموردين', 'is_sensitive' => false],
            ['code' => 'review_shop_approvals', 'group_code' => 'verifications', 'name_ar' => 'مراجعة اعتماد المتاجر', 'is_sensitive' => false],
            ['code' => 'revoke_supplier_approvals', 'group_code' => 'verifications', 'name_ar' => 'إلغاء اعتماد الموردين', 'is_sensitive' => true],
            ['code' => 'revoke_shop_approvals', 'group_code' => 'verifications', 'name_ar' => 'إلغاء اعتماد المتاجر', 'is_sensitive' => true],
            ['code' => 'view_products', 'group_code' => 'products', 'name_ar' => 'عرض المنتجات', 'is_sensitive' => false],
            ['code' => 'moderate_products', 'group_code' => 'products', 'name_ar' => 'الإشراف على المنتجات', 'is_sensitive' => false],
            ['code' => 'view_orders', 'group_code' => 'orders', 'name_ar' => 'عرض الطلبات', 'is_sensitive' => false],
            ['code' => 'manage_order_disputes', 'group_code' => 'orders', 'name_ar' => 'معالجة نزاعات الطلبات', 'is_sensitive' => true],
            ['code' => 'view_reports', 'group_code' => 'reports', 'name_ar' => 'عرض التقارير والإحصائيات', 'is_sensitive' => false],
            ['code' => 'view_private_documents', 'group_code' => 'security', 'name_ar' => 'الاطلاع على الوثائق الخاصة', 'is_sensitive' => true],
            ['code' => 'view_audit_logs', 'group_code' => 'security', 'name_ar' => 'عرض سجل التدقيق', 'is_sensitive' => true],
            ['code' => 'manage_platform_admins', 'group_code' => 'security', 'name_ar' => 'إدارة مسؤولي المنصة والأدوار', 'is_sensitive' => true],
            ['code' => 'manage_platform_settings', 'group_code' => 'settings', 'name_ar' => 'إدارة إعدادات المنصة العامة', 'is_sensitive' => true],
            ['code' => 'manage_product_catalog_schema', 'group_code' => 'products', 'name_ar' => 'إدارة فئات وخصائص المنتجات وإعدادات القطاعات', 'is_sensitive' => false],
        ];

        foreach ($permissions as $permission) {
            DB::table('platform_permissions')->insertOrIgnore([
                'code' => $permission['code'],
                'group_code' => $permission['group_code'],
                'name_ar' => $permission['name_ar'],
                'is_sensitive' => $permission['is_sensitive'],
                'created_at' => $now,
                'updated_at' => $now,
            ]);
        }

        $rolePermissions = [
            'platform_super_admin' => array_column($permissions, 'code'),
            'platform_admin' => [
                'access_platform_panel',
                'view_users',
                'manage_users',
                'suspend_users',
                'view_businesses',
                'manage_businesses',
                'manage_business_locations',
                'manage_business_memberships',
                'manage_business_categories',
                'view_verifications',
                'review_supplier_approvals',
                'review_shop_approvals',
                'revoke_supplier_approvals',
                'revoke_shop_approvals',
                'view_products',
                'moderate_products',
                'view_orders',
                'manage_order_disputes',
                'view_reports',
                'manage_product_catalog_schema',
            ],
            'platform_supervisor' => [
                'access_platform_panel',
                'view_users',
                'view_businesses',
                'view_verifications',
                'view_products',
                'view_orders',
                'view_reports',
            ],
        ];

        // Additive-only idempotent sync on composite PK (role_code, permission_code).
        foreach ($rolePermissions as $roleCode => $codes) {
            foreach ($codes as $permissionCode) {
                DB::table('platform_role_permissions')->insertOrIgnore([
                    'role_code' => $roleCode,
                    'permission_code' => $permissionCode,
                    'created_at' => $now,
                ]);
            }
        }
    }
}
