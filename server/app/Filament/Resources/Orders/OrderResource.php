<?php

declare(strict_types=1);

namespace App\Filament\Resources\Orders;

use App\Enums\Order\OrderAggregateStatus;
use App\Filament\Resources\Orders\Pages\ListOrders;
use App\Filament\Resources\Orders\Pages\ViewOrder;
use App\Filament\Resources\Orders\RelationManagers\ItemsRelationManager;
use App\Filament\Resources\Orders\RelationManagers\RecipientsRelationManager;
use App\Models\Order;
use App\Models\User;
use App\Services\Order\OrderAggregateStatusResolver;
use Filament\Actions\ViewAction;
use Filament\Facades\Filament;
use Filament\Infolists\Components\TextEntry;
use Filament\Resources\Resource;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\Gate;

final class OrderResource extends Resource
{
    protected static ?string $model = Order::class;

    protected static string|\UnitEnum|null $navigationGroup = 'الطلبات والعمليات';

    protected static string|\BackedEnum|null $navigationIcon = Heroicon::OutlinedClipboardDocumentList;

    protected static ?int $navigationSort = 1;

    protected static ?string $navigationLabel = 'الطلبات';

    protected static ?string $modelLabel = 'طلب';

    protected static ?string $pluralModelLabel = 'الطلبات';

    public static function canViewAny(): bool
    {
        $user = Filament::auth()->user();

        return $user instanceof User
            && Gate::forUser($user)->allows('viewOrders');
    }

    public static function canView(Model $record): bool
    {
        return $record instanceof Order && self::canViewAny();
    }

    public static function canCreate(): bool
    {
        return false;
    }

    public static function canEdit(Model $record): bool
    {
        return false;
    }

    public static function canDelete(Model $record): bool
    {
        return false;
    }

    public static function canDeleteAny(): bool
    {
        return false;
    }

    public static function getEloquentQuery(): Builder
    {
        abort_unless(self::canViewAny(), 403);

        return parent::getEloquentQuery()
            ->with([
                'user',
                'buyerBusiness',
                'recipients.response',
                'recipients.items.orderItem',
                'recipients.items.response.selection',
            ])
            ->withCount(['items', 'recipients']);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('created_at', 'desc')
            ->columns([
                TextColumn::make('order_number')
                    ->label('رقم الطلب')
                    ->searchable()
                    ->sortable()
                    ->placeholder('—'),

                TextColumn::make('buyer_business_name')
                    ->label('النشاط المشتري')
                    ->searchable()
                    ->placeholder('—'),

                TextColumn::make('user.display_name')
                    ->label('صاحب الطلب')
                    ->searchable(),

                TextColumn::make('aggregate_status')
                    ->label('الحالة الإجمالية')
                    ->badge()
                    ->state(fn (Order $record): string => app(OrderAggregateStatusResolver::class)->resolve($record)->value)
                    ->formatStateUsing(fn (string $state): string => self::aggregateStatusLabel($state))
                    ->color(fn (string $state): string => self::aggregateStatusColor($state)),

                TextColumn::make('items_count')
                    ->label('الأصناف')
                    ->alignCenter(),

                TextColumn::make('recipients_count')
                    ->label('الموردون')
                    ->alignCenter(),

                TextColumn::make('created_at')
                    ->label('تاريخ الإنشاء')
                    ->dateTime()
                    ->sortable(),
            ])
            ->filters([
                SelectFilter::make('status')
                    ->label('الحالة المخزنة')
                    ->options([
                        'pending' => 'قيد الانتظار',
                        'confirmed' => 'مؤكد',
                        'preparing' => 'قيد التجهيز',
                        'ready_for_delivery' => 'جاهز للتوصيل',
                        'out_for_delivery' => 'خارج للتوصيل',
                        'delivered' => 'تم التسليم',
                        'cancelled' => 'ملغي',
                    ]),
            ])
            ->recordActions([
                ViewAction::make()->label('عرض التفاصيل'),
            ])
            ->toolbarActions([]);
    }

    public static function infolist(Schema $schema): Schema
    {
        return $schema->components([
            Section::make('بيانات الطلب')
                ->schema([
                    TextEntry::make('order_number')->label('رقم الطلب')->placeholder('—'),
                    TextEntry::make('buyer_business_name')->label('النشاط المشتري')->placeholder('—'),
                    TextEntry::make('user.display_name')->label('صاحب الطلب'),
                    TextEntry::make('user.username')->label('اسم المستخدم'),
                    TextEntry::make('aggregate_status')
                        ->label('الحالة الإجمالية')
                        ->badge()
                        ->state(fn (Order $record): string => app(OrderAggregateStatusResolver::class)->resolveCurrent($record)->value)
                        ->formatStateUsing(fn (string $state): string => self::aggregateStatusLabel($state))
                        ->color(fn (string $state): string => self::aggregateStatusColor($state)),
                    TextEntry::make('status')
                        ->label('الحالة الأساسية')
                        ->formatStateUsing(fn (?string $state): string => match ($state) {
                            'pending' => 'قيد الانتظار',
                            'confirmed' => 'مؤكد',
                            'preparing' => 'قيد التجهيز',
                            'ready_for_delivery' => 'جاهز للتوصيل',
                            'out_for_delivery' => 'خارج للتوصيل',
                            'delivered' => 'تم التسليم',
                            'cancelled' => 'ملغي',
                            default => $state ?? 'غير محدد',
                        }),
                    TextEntry::make('version')->label('الإصدار'),
                    TextEntry::make('created_at')->label('تاريخ الإنشاء')->dateTime(),
                    TextEntry::make('notes')->label('ملاحظات الطلب')->placeholder('لا توجد ملاحظات')->columnSpanFull(),
                ])
                ->columns(2),
        ]);
    }

    public static function getRelations(): array
    {
        return [
            ItemsRelationManager::class,
            RecipientsRelationManager::class,
        ];
    }

    public static function getPages(): array
    {
        return [
            'index' => ListOrders::route('/'),
            'view' => ViewOrder::route('/{record}'),
        ];
    }

    private static function aggregateStatusLabel(string $state): string
    {
        return match ($state) {
            OrderAggregateStatus::PendingResponses->value => 'بانتظار ردود الموردين',
            OrderAggregateStatus::ResponsesReceived->value => 'وصلت ردود الموردين',
            OrderAggregateStatus::SuppliersSelected->value => 'تم اختيار الموردين',
            OrderAggregateStatus::InFulfillment->value => 'قيد التنفيذ',
            OrderAggregateStatus::PartiallyCompleted->value => 'مكتمل جزئياً',
            OrderAggregateStatus::Completed->value => 'مكتمل',
            OrderAggregateStatus::Cancelled->value => 'ملغي',
            OrderAggregateStatus::Expired->value => 'منتهي',
            default => $state,
        };
    }

    private static function aggregateStatusColor(string $state): string
    {
        return match ($state) {
            OrderAggregateStatus::Completed->value => 'success',
            OrderAggregateStatus::PartiallyCompleted->value,
            OrderAggregateStatus::InFulfillment->value,
            OrderAggregateStatus::SuppliersSelected->value => 'info',
            OrderAggregateStatus::ResponsesReceived->value,
            OrderAggregateStatus::PendingResponses->value => 'warning',
            OrderAggregateStatus::Cancelled->value,
            OrderAggregateStatus::Expired->value => 'danger',
            default => 'gray',
        };
    }
}
