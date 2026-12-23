<?php

declare(strict_types=1);

namespace App\Filament\Widgets;

use App\Filament\Resources\Orders\OrderResource;
use App\Models\Order;
use App\Models\User;
use Filament\Facades\Filament;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use Filament\Widgets\TableWidget;
use Illuminate\Support\Facades\Gate;

final class RecentOrdersWidget extends TableWidget
{
    protected static ?int $sort = 3;

    protected static ?string $heading = 'أحدث الطلبات';

    protected int|string|array $columnSpan = 'full';

    public static function canView(): bool
    {
        $user = Filament::auth()->user();

        return $user instanceof User
            && Gate::forUser($user)->allows('viewOrders');
    }

    public function table(Table $table): Table
    {
        return $table
            ->query(
                Order::query()
                    ->with(['user'])
                    ->withCount(['items', 'recipients'])
                    ->latest('created_at')
                    ->limit(5),
            )
            ->columns([
                TextColumn::make('order_number')->label('رقم الطلب')->placeholder('—'),
                TextColumn::make('buyer_business_name')->label('النشاط المشتري')->placeholder('—'),
                TextColumn::make('user.display_name')->label('صاحب الطلب'),
                TextColumn::make('items_count')->label('الأصناف')->alignCenter(),
                TextColumn::make('recipients_count')->label('الموردون')->alignCenter(),
                TextColumn::make('created_at')->label('التاريخ')->dateTime(),
            ])
            ->recordUrl(fn (Order $record): string => OrderResource::getUrl('view', ['record' => $record]))
            ->paginated(false);
    }
}
