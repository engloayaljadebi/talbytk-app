<?php

namespace App\Providers;

use App\Models\User;
use App\OpenApi\ApplyAttendanceContracts;
use App\OpenApi\ApplyCommercialInputBounds;
use App\Services\Platform\PlatformPermissionResolver;
use Aws\CommandInterface;
use Aws\Middleware;
use Dedoc\Scramble\Scramble;
use Illuminate\Http\Middleware\TrustProxies;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Gate;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    /**
     * Maps legacy camelCase Gate names to canonical snake_case permission codes
     * stored in `platform_permissions`.
     *
     * @var array<string, string>
     */
    public const PLATFORM_ABILITY_MAP = [
        'accessPlatformPanel' => 'access_platform_panel',
        'viewUsers' => 'view_users',
        'manageUsers' => 'manage_users',
        'suspendUsers' => 'suspend_users',
        'viewBusinesses' => 'view_businesses',
        'manageBusinesses' => 'manage_businesses',
        'manageBusinessLocations' => 'manage_business_locations',
        'manageBusinessMemberships' => 'manage_business_memberships',
        'manageBusinessCategories' => 'manage_business_categories',
        'viewVerifications' => 'view_verifications',
        'reviewSupplierApprovals' => 'review_supplier_approvals',
        'reviewShopApprovals' => 'review_shop_approvals',
        'revokeSupplierApprovals' => 'revoke_supplier_approvals',
        'revokeShopApprovals' => 'revoke_shop_approvals',
        'viewProducts' => 'view_products',
        'moderateProducts' => 'moderate_products',
        'viewOrders' => 'view_orders',
        'manageOrderDisputes' => 'manage_order_disputes',
        'viewReports' => 'view_reports',
        'viewPrivateDocuments' => 'view_private_documents',
        'viewAuditLogs' => 'view_audit_logs',
        'managePlatformAdmins' => 'manage_platform_admins',
        'managePlatformSettings' => 'manage_platform_settings',
        'manageProductCatalogSchema' => 'manage_product_catalog_schema',
    ];

    /**
     * Register any application services.
     */
    public function register(): void
    {
        //
    }

    /**
     * Bootstrap any application services.
     */
    public function boot(): void
    {
        if (config('app.trust_proxies', false) === true) {
            TrustProxies::at('*');
            TrustProxies::withHeaders(
                Request::HEADER_X_FORWARDED_FOR | Request::HEADER_X_FORWARDED_PROTO,
            );
        }

        Storage::extend('supabase-s3', static function ($app, array $config) {
            $disk = $app['filesystem']->createS3Driver($config);

            // Supabase manages visibility at the bucket level and does not support object ACLs.
            $disk->getClient()->getHandlerList()->appendInit(
                Middleware::mapCommand(static function (CommandInterface $command): CommandInterface {
                    unset($command['ACL']);

                    return $command;
                }),
                'supabase-storage-acl',
            );

            return $disk;
        });

        $resolver = app(PlatformPermissionResolver::class);

        foreach (self::PLATFORM_ABILITY_MAP as $gateName => $permissionCode) {
            $check = static fn (User $user): bool => $resolver->hasPermission($user, $permissionCode);

            Gate::define($gateName, $check);
            Gate::define($permissionCode, $check);
        }

        Scramble::afterOpenApiGenerated(
            new ApplyCommercialInputBounds,
        );

        Scramble::afterOpenApiGenerated(
            new ApplyAttendanceContracts,
        );
    }
}
