<?php

declare(strict_types=1);

namespace App\Filament\Resources\Businesses\RelationManagers;

use App\Filament\Resources\Businesses\BusinessResource;
use Filament\Resources\RelationManagers\RelationManager;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;

final class VerificationsRelationManager extends RelationManager
{
    protected static string $relationship = 'verifications';

    protected static ?string $title = 'سجل الاعتمادات';

    public static function canViewForRecord(Model $ownerRecord, string $pageClass): bool
    {
        return BusinessResource::canView($ownerRecord);
    }

    public function table(Table $table): Table
    {
        return $table
            ->modifyQueryUsing(fn (Builder $query): Builder => $query->with(['requestedBy', 'reviewedBy']))
            ->defaultSort('requested_at', 'desc')
            ->columns([
                TextColumn::make('verification_type_code')
                    ->label('النوع')
                    ->formatStateUsing(fn (string $state): string => match ($state) {
                        'supplier_approval' => 'اعتماد مورد',
                        'shop_approval' => 'اعتماد متجر',
                        default => $state,
                    }),
                TextColumn::make('status')
                    ->label('الحالة')
                    ->badge()
                    ->formatStateUsing(fn (string $state): string => match ($state) {
                        'pending' => 'قيد المراجعة',
                        'requires_info' => 'مطلوب استكمال معلومات',
                        'approved' => 'مقبول',
                        'rejected' => 'مرفوض',
                        'revoked' => 'ملغى',
                        'expired' => 'منتهي',
                        default => $state,
                    }),
                TextColumn::make('requestedBy.display_name')->label('مقدم الطلب')->placeholder('النظام'),
                TextColumn::make('reviewedBy.display_name')->label('المراجع')->placeholder('تلقائي / غير مراجع'),
                TextColumn::make('requested_at')->label('تاريخ الطلب')->dateTime(),
                TextColumn::make('reviewed_at')->label('تاريخ القرار')->dateTime()->placeholder('—'),
            ])
            ->headerActions([])
            ->recordActions([])
            ->toolbarActions([]);
    }
}
