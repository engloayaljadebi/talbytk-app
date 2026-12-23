<?php

declare(strict_types=1);

namespace App\Filament\Resources\Orders\RelationManagers;

use App\Enums\Order\FulfillmentStatus;
use App\Filament\Resources\Orders\OrderResource;
use App\Models\OrderRecipient;
use Filament\Actions\Action;
use Filament\Infolists\Components\RepeatableEntry;
use Filament\Infolists\Components\TextEntry;
use Filament\Resources\RelationManagers\RelationManager;
use Filament\Schemas\Components\Section;
use Filament\Tables\Columns\IconColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;

final class RecipientsRelationManager extends RelationManager
{
    protected static string $relationship = 'recipients';

    protected static ?string $title = 'الموردون المستلمون وحالات التنفيذ';

    public static function canViewForRecord(Model $ownerRecord, string $pageClass): bool
    {
        return OrderResource::canView($ownerRecord);
    }

    public function table(Table $table): Table
    {
        return $table
            ->modifyQueryUsing(fn (Builder $query): Builder => $query->with([
                'response',
                'items.orderItem',
                'items.response.selection',
                'fulfillmentHistory.actor',
            ]))
            ->columns([
                TextColumn::make('supplier_name')->label('المورد')->searchable(),
                IconColumn::make('has_response')
                    ->label('تم الرد؟')
                    ->state(fn ($record): bool => $record->response !== null)
                    ->boolean(),
                TextColumn::make('fulfillment_status')
                    ->label('حالة التنفيذ')
                    ->badge()
                    ->placeholder('لم يبدأ')
                    ->formatStateUsing(fn (FulfillmentStatus|string|null $state): string => self::statusLabel($state)),
                TextColumn::make('fulfillment_version')->label('الإصدار')->alignCenter(),
                TextColumn::make('updated_at')->label('آخر تحديث')->dateTime(),
            ])
            ->headerActions([])
            ->recordActions([
                Action::make('viewRecipientDetails')
                    ->label('عرض الرد والسجل')
                    ->icon('heroicon-o-eye')
                    ->color('info')
                    ->authorize(fn (OrderRecipient $record): bool => OrderResource::canView($this->getOwnerRecord()))
                    ->modalHeading(fn (OrderRecipient $record): string => "تفاصيل المورد: {$record->supplier_name}")
                    ->modalSubmitAction(false)
                    ->modalCancelActionLabel('إغلاق')
                    ->schema([
                        Section::make('رد المورد')
                            ->schema([
                                TextEntry::make('response.responded_at')
                                    ->label('تاريخ الرد')
                                    ->dateTime()
                                    ->placeholder('لم يرد بعد'),
                                TextEntry::make('response.notes')
                                    ->label('ملاحظات المورد')
                                    ->placeholder('—'),
                            ])
                            ->columns(2),

                        Section::make('ردود الأصناف والتخصيصات')
                            ->schema([
                                RepeatableEntry::make('items')
                                    ->label('')
                                    ->schema([
                                        TextEntry::make('orderItem.product_name')->label('المنتج')->placeholder('—'),
                                        TextEntry::make('response.availability_status')->label('التوفر')->badge()->placeholder('بانتظار الرد'),
                                        TextEntry::make('response.offered_unit_price')->label('السعر المعروض')->numeric(decimalPlaces: 2)->placeholder('—'),
                                        TextEntry::make('response.offered_quantity')->label('الكمية المعروضة')->placeholder('—'),
                                        TextEntry::make('response.selection.selected_quantity')->label('الكمية المختارة')->placeholder('—'),
                                    ])
                                    ->columns(5),
                            ]),

                        Section::make('سجل انتقالات التنفيذ')
                            ->schema([
                                RepeatableEntry::make('fulfillmentHistory')
                                    ->label('')
                                    ->schema([
                                        TextEntry::make('from_status')
                                            ->label('من')
                                            ->formatStateUsing(fn (FulfillmentStatus|string|null $state): string => self::statusLabel($state)),
                                        TextEntry::make('to_status')
                                            ->label('إلى')
                                            ->formatStateUsing(fn (FulfillmentStatus|string|null $state): string => self::statusLabel($state)),
                                        TextEntry::make('actor.display_name')
                                            ->label('المنفذ')
                                            ->placeholder('النظام'),
                                        TextEntry::make('created_at')
                                            ->label('التاريخ')
                                            ->dateTime(),
                                    ])
                                    ->columns(4),
                            ]),
                    ]),
            ])
            ->toolbarActions([]);
    }

    private static function statusLabel(FulfillmentStatus|string|null $state): string
    {
        return match ($state instanceof FulfillmentStatus ? $state->value : $state) {
            FulfillmentStatus::Confirmed->value => 'مؤكد',
            FulfillmentStatus::Preparing->value => 'قيد التجهيز',
            FulfillmentStatus::ReadyForDelivery->value => 'جاهز للتوصيل',
            FulfillmentStatus::OutForDelivery->value => 'خارج للتوصيل',
            FulfillmentStatus::Delivered->value => 'تم التسليم',
            null => 'لم يبدأ',
            default => (string) $state,
        };
    }
}
