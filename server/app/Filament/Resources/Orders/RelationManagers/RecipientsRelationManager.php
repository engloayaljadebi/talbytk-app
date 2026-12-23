<?php

declare(strict_types=1);

namespace App\Filament\Resources\Orders\RelationManagers;

use App\Enums\Order\FulfillmentStatus;
use App\Filament\Resources\Orders\OrderResource;
use Filament\Resources\RelationManagers\RelationManager;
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
            ->modifyQueryUsing(fn (Builder $query): Builder => $query->with(['response', 'fulfillmentHistory']))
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
                    ->formatStateUsing(fn (FulfillmentStatus|string|null $state): string => match ($state instanceof FulfillmentStatus ? $state->value : $state) {
                        FulfillmentStatus::Confirmed->value => 'مؤكد',
                        FulfillmentStatus::Preparing->value => 'قيد التجهيز',
                        FulfillmentStatus::ReadyForDelivery->value => 'جاهز للتوصيل',
                        FulfillmentStatus::OutForDelivery->value => 'خارج للتوصيل',
                        FulfillmentStatus::Delivered->value => 'تم التسليم',
                        null => 'لم يبدأ',
                        default => (string) $state,
                    }),
                TextColumn::make('fulfillment_version')->label('الإصدار')->alignCenter(),
                TextColumn::make('updated_at')->label('آخر تحديث')->dateTime(),
            ])
            ->headerActions([])
            ->recordActions([])
            ->toolbarActions([]);
    }
}
