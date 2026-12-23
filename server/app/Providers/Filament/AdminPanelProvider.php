<?php

namespace App\Providers\Filament;

use App\Filament\Pages\Auth\AdminLogin;
use App\Filament\Pages\ReferenceDataPage;
use App\Filament\Resources\AuditLogs\AuditLogResource;
use App\Filament\Resources\BusinessCategories\BusinessCategoryResource;
use App\Filament\Resources\Businesses\BusinessResource;
use App\Filament\Resources\Orders\OrderResource;
use App\Filament\Resources\PlatformPermissionGrants\PlatformPermissionGrantResource;
use App\Filament\Resources\PlatformRoleAssignments\PlatformRoleAssignmentResource;
use App\Filament\Resources\PlatformRoles\PlatformRoleResource;
use App\Filament\Resources\PlatformSettings\PlatformSettingResource;
use App\Filament\Resources\ProductAttributes\ProductAttributeResource;
use App\Filament\Resources\ProductCategories\ProductCategoryResource;
use App\Filament\Resources\Products\ProductResource;
use App\Filament\Resources\Users\UserResource;
use App\Filament\Resources\Verifications\VerificationResource;
use App\Filament\Widgets\PendingVerificationsWidget;
use App\Filament\Widgets\PlatformStatsWidget;
use App\Filament\Widgets\RecentOrdersWidget;
use App\Http\Middleware\SetAdminLocale;
use Filament\Http\Middleware\Authenticate;
use Filament\Http\Middleware\DisableBladeIconComponents;
use Filament\Http\Middleware\DispatchServingFilamentEvent;
use Filament\Pages\Dashboard;
use Filament\Panel;
use Filament\PanelProvider;
use Filament\Support\Colors\Color;
use Illuminate\Cookie\Middleware\AddQueuedCookiesToResponse;
use Illuminate\Cookie\Middleware\EncryptCookies;
use Illuminate\Foundation\Http\Middleware\VerifyCsrfToken;
use Illuminate\Routing\Middleware\SubstituteBindings;
use Illuminate\Session\Middleware\AuthenticateSession;
use Illuminate\Session\Middleware\StartSession;
use Illuminate\View\Middleware\ShareErrorsFromSession;

class AdminPanelProvider extends PanelProvider
{
    public function panel(Panel $panel): Panel
    {
        return $panel
            ->default()
            ->id('admin')
            ->path('admin')
            ->brandName('طلبيتك')
            ->colors([
                'primary' => Color::Emerald,
                'gray' => Color::Slate,
            ])
            ->sidebarFullyCollapsibleOnDesktop()
            ->navigationGroups([
                'المستخدمون والاعتمادات',
                'الأنشطة والتجارة',
                'إدارة القطاعات والكتالوج',
                'الطلبات والعمليات',
                'الأمان والصلاحيات',
            ])
            ->authGuard('web')
            ->login(AdminLogin::class)
            ->pages([
                Dashboard::class,
                ReferenceDataPage::class,
            ])
            ->resources([
                UserResource::class,
                VerificationResource::class,
                BusinessResource::class,
                ProductResource::class,
                BusinessCategoryResource::class,
                PlatformSettingResource::class,
                ProductCategoryResource::class,
                ProductAttributeResource::class,
                OrderResource::class,
                PlatformRoleResource::class,
                PlatformRoleAssignmentResource::class,
                PlatformPermissionGrantResource::class,
                AuditLogResource::class,
            ])
            ->widgets([
                PlatformStatsWidget::class,
                PendingVerificationsWidget::class,
                RecentOrdersWidget::class,
            ])
            ->middleware([
                EncryptCookies::class,
                AddQueuedCookiesToResponse::class,
                StartSession::class,
                AuthenticateSession::class,
                ShareErrorsFromSession::class,
                VerifyCsrfToken::class,
                SubstituteBindings::class,
                DisableBladeIconComponents::class,
                DispatchServingFilamentEvent::class,
                SetAdminLocale::class,
            ])
            ->authMiddleware([
                Authenticate::class,
            ], isPersistent: true);
    }
}
