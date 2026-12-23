<?php

declare(strict_types=1);

namespace App\Filament\Resources\Orders\RelationManagers;

use App\Filament\Resources\Orders\OrderResource;
use Filament\Resources\RelationManagers\RelationManager;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Model;

final class ItemsRelationManager extends RelationManager
{
    protected static string $relationship = 'items';

    protected static ?string $title = 'أصناف الطلب';

    public static function canViewForRecord(Model $ownerRecord, string $pageClass): bool
    {
        return OrderResource::canView($ownerRecord);
    }

    public function table(Table $table): Table
    {
        return $table
            ->columns([
                TextColumn::make('product_name')->label('اسم الصنف')->searchable(),
                TextColumn::make('item_type')
                    ->label('النوع')
                    ->badge()
                    ->formatStateUsing(fn (?string $state): string => $state === 'manual' ? 'يدوي' : 'كتالوج'),
                TextColumn::make('supplier_name')->label('المورد')->placeholder('—'),
                TextColumn::make('unit')->label('الوحدة')->placeholder('—'),
                TextColumn::make('unit_price')->label('سعر الوحدة')->numeric(decimalPlaces: 2),
                TextColumn::make('quantity')->label('الكمية')->alignCenter(),
                TextColumn::make('note')->label('ملاحظة')->placeholder('—')->toggleable(isToggledHiddenByDefault: true),
            ])
            ->headerActions([])
            ->recordActions([])
            ->toolbarActions([]);
    }
}
