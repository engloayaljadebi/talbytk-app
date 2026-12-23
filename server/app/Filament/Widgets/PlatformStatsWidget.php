<?php

declare(strict_types=1);

namespace App\Filament\Widgets;

use App\Models\Business;
use App\Models\Order;
use App\Models\Product;
use App\Models\User;
use App\Models\Verification;
use Filament\Facades\Filament;
use Filament\Widgets\StatsOverviewWidget;
use Filament\Widgets\StatsOverviewWidget\Stat;
use Illuminate\Support\Facades\Gate;

final class PlatformStatsWidget extends StatsOverviewWidget
{
    protected static ?int $sort = 1;

    public static function canView(): bool
    {
        $user = Filament::auth()->user();

        return $user instanceof User
            && Gate::forUser($user)->allows('viewReports');
    }

    protected function getStats(): array
    {
        $userStats = User::query()
            ->selectRaw("
                COUNT(*) AS total,
                COALESCE(SUM(CASE WHEN status = 'active' THEN 1 ELSE 0 END), 0) AS active_count,
                COALESCE(SUM(CASE WHEN status = 'suspended' THEN 1 ELSE 0 END), 0) AS suspended_count
            ")
            ->first();

        $businessStats = Business::query()
            ->selectRaw("
                COUNT(*) AS total,
                COALESCE(SUM(CASE WHEN status = 'active' THEN 1 ELSE 0 END), 0) AS active_count
            ")
            ->first();

        $productStats = Product::query()
            ->selectRaw('
                COUNT(*) AS total,
                COALESCE(SUM(CASE WHEN is_available = true THEN 1 ELSE 0 END), 0) AS available_count
            ')
            ->first();

        $orderStats = Order::query()
            ->selectRaw("
                COUNT(*) AS total,
                COALESCE(SUM(CASE WHEN status = 'cancelled' THEN 1 ELSE 0 END), 0) AS cancelled_count,
                COALESCE(SUM(CASE WHEN status <> 'cancelled' AND created_at >= ? THEN 1 ELSE 0 END), 0) AS today_active_count
            ", [today()->startOfDay()])
            ->first();

        $pendingVerifications = Verification::query()
            ->whereIn('verification_type_code', ['supplier_approval', 'shop_approval'])
            ->where('status', 'pending')
            ->count();

        $activeOrders = ((int) ($orderStats->total ?? 0)) - ((int) ($orderStats->cancelled_count ?? 0));

        return [
            Stat::make('المستخدمون', (string) ($userStats->total ?? 0))
                ->description("نشط: {$userStats->active_count} | موقوف: {$userStats->suspended_count}")
                ->color('primary'),

            Stat::make('الأنشطة التجارية', (string) ($businessStats->total ?? 0))
                ->description("الأنشطة النشطة: {$businessStats->active_count}")
                ->color('info'),

            Stat::make('المنتجات', (string) ($productStats->total ?? 0))
                ->description("متاح: {$productStats->available_count}")
                ->color('success'),

            Stat::make('الطلبات (غير الملغاة)', (string) $activeOrders)
                ->description("اليوم: {$orderStats->today_active_count} | ملغى: {$orderStats->cancelled_count}")
                ->color('gray'),

            Stat::make('طلبات اعتماد معلقة', (string) $pendingVerifications)
                ->description('تحتاج مراجعة إدارية')
                ->color($pendingVerifications > 0 ? 'warning' : 'success'),
        ];
    }
}
