<?php

declare(strict_types=1);

namespace App\Filament\Resources\Businesses;

use App\Filament\Resources\Businesses\Pages\ListBusinesses;
use App\Filament\Resources\Businesses\Pages\ViewBusiness;
use App\Filament\Resources\Businesses\RelationManagers\ContactsRelationManager;
use App\Filament\Resources\Businesses\RelationManagers\LocationsRelationManager;
use App\Filament\Resources\Businesses\RelationManagers\MembershipsRelationManager;
use App\Filament\Resources\Businesses\RelationManagers\SettingsRelationManager;
use App\Filament\Resources\Businesses\RelationManagers\VerificationsRelationManager;
use App\Models\Business;
use App\Models\BusinessCategory;
use App\Models\User;
use Filament\Actions\ViewAction;
use Filament\Facades\Filament;
use Filament\Infolists\Components\RepeatableEntry;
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

final class BusinessResource extends Resource
{
    protected static ?string $model = Business::class;

    protected static string|\UnitEnum|null $navigationGroup = 'الأنشطة والتجارة';

    protected static string|\BackedEnum|null $navigationIcon = Heroicon::OutlinedBuildingStorefront;

    protected static ?int $navigationSort = 1;

    protected static ?string $navigationLabel = 'الأنشطة التجارية';

    protected static ?string $modelLabel = 'نشاط تجاري';

    protected static ?string $pluralModelLabel = 'الأنشطة التجارية';

    public static function canViewAny(): bool
    {
        $user = Filament::auth()->user();

        return $user instanceof User
            && Gate::forUser($user)->allows('viewBusinesses');
    }

    public static function canView(Model $record): bool
    {
        return $record instanceof Business && self::canViewAny();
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
            ->with(['categories', 'capabilities'])
            ->withCount(['locations', 'memberships', 'suppliedProducts', 'contacts']);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('created_at', 'desc')
            ->columns([
                TextColumn::make('name')
                    ->label('اسم النشاط')
                    ->searchable()
                    ->sortable(),

                TextColumn::make('categories.name_ar')
                    ->label('الفئة')
                    ->badge()
                    ->placeholder('غير محدد'),

                TextColumn::make('capabilities.code')
                    ->label('القدرات')
                    ->badge()
                    ->formatStateUsing(fn (string $state): string => match ($state) {
                        'supplier' => 'مورد',
                        'shop' => 'متجر',
                        default => $state,
                    })
                    ->color(fn (string $state): string => match ($state) {
                        'supplier' => 'info',
                        'shop' => 'success',
                        default => 'gray',
                    }),

                TextColumn::make('status')
                    ->label('الحالة')
                    ->badge()
                    ->formatStateUsing(fn (string $state): string => match ($state) {
                        'active' => 'نشط',
                        'suspended' => 'موقوف',
                        'closed' => 'مغلق',
                        default => $state,
                    })
                    ->color(fn (string $state): string => match ($state) {
                        'active' => 'success',
                        'suspended' => 'warning',
                        'closed' => 'danger',
                        default => 'gray',
                    }),

                TextColumn::make('locations_count')
                    ->label('الفروع')
                    ->sortable()
                    ->alignCenter(),

                TextColumn::make('memberships_count')
                    ->label('الأعضاء')
                    ->sortable()
                    ->alignCenter(),

                TextColumn::make('supplied_products_count')
                    ->label('المنتجات')
                    ->sortable()
                    ->alignCenter(),

                TextColumn::make('created_at')
                    ->label('تاريخ الإنشاء')
                    ->dateTime()
                    ->sortable(),
            ])
            ->filters([
                SelectFilter::make('status')
                    ->label('الحالة')
                    ->options([
                        'active' => 'نشط',
                        'suspended' => 'موقوف',
                        'closed' => 'مغلق',
                    ]),

                SelectFilter::make('category')
                    ->label('فئة النشاط')
                    ->options(fn (): array => BusinessCategory::query()
                        ->orderBy('sort_order')
                        ->orderBy('name_ar')
                        ->pluck('name_ar', 'id')
                        ->all())
                    ->query(function (Builder $query, array $data): Builder {
                        $value = $data['value'] ?? null;

                        if (! is_string($value) || $value === '') {
                            return $query;
                        }

                        return $query->whereHas(
                            'categories',
                            fn (Builder $q): Builder => $q->where('business_categories.id', $value),
                        );
                    }),

                SelectFilter::make('capability')
                    ->label('القدرة التجارية')
                    ->options([
                        'supplier' => 'مورد',
                        'shop' => 'متجر',
                    ])
                    ->query(function (Builder $query, array $data): Builder {
                        $value = $data['value'] ?? null;

                        if (! is_string($value) || $value === '') {
                            return $query;
                        }

                        return $query->whereHas(
                            'capabilities',
                            fn (Builder $q): Builder => $q
                                ->where('business_capabilities.code', $value)
                                ->whereNull('business_capability_assignments.disabled_at'),
                        );
                    }),
            ])
            ->recordActions([
                ViewAction::make()->label('عرض'),
            ])
            ->toolbarActions([]);
    }

    public static function infolist(Schema $schema): Schema
    {
        return $schema->components([
            Section::make('بيانات النشاط التجاري')
                ->schema([
                    TextEntry::make('name')->label('الاسم التجاري'),
                    TextEntry::make('legal_name')->label('الاسم القانوني')->placeholder('غير محدد'),
                    TextEntry::make('status')
                        ->label('الحالة')
                        ->badge()
                        ->formatStateUsing(fn (?string $state): string => match ($state) {
                            'active' => 'نشط',
                            'suspended' => 'موقوف',
                            'closed' => 'مغلق',
                            default => $state ?? 'غير محدد',
                        }),
                    TextEntry::make('categories.name_ar')->label('الفئة')->badge(),
                    TextEntry::make('description')->label('الوصف')->placeholder('لا يوجد وصف')->columnSpanFull(),
                ])
                ->columns(2),

            Section::make('القدرات والإحصائيات')
                ->schema([
                    RepeatableEntry::make('capabilities')
                        ->label('القدرات التجارية')
                        ->schema([
                            TextEntry::make('code')
                                ->label('القدرة')
                                ->formatStateUsing(fn (string $state): string => match ($state) {
                                    'supplier' => 'مورد',
                                    'shop' => 'متجر',
                                    default => $state,
                                }),
                            TextEntry::make('pivot.enabled_at')->label('تاريخ التفعيل')->dateTime()->placeholder('—'),
                            TextEntry::make('pivot.disabled_at')->label('تاريخ التعطيل')->dateTime()->placeholder('مفعّلة'),
                        ])
                        ->columns(3)
                        ->columnSpanFull(),

                    TextEntry::make('locations_count')
                        ->label('عدد الفروع')
                        ->state(fn (Business $record): int => (int) ($record->locations_count ?? $record->locations()->count())),
                    TextEntry::make('memberships_count')
                        ->label('عدد الأعضاء')
                        ->state(fn (Business $record): int => (int) ($record->memberships_count ?? $record->memberships()->count())),
                    TextEntry::make('supplied_products_count')
                        ->label('عدد المنتجات')
                        ->state(fn (Business $record): int => (int) ($record->supplied_products_count ?? $record->suppliedProducts()->count())),
                ])
                ->columns(3),
        ]);
    }

    public static function getRelations(): array
    {
        return [
            LocationsRelationManager::class,
            ContactsRelationManager::class,
            MembershipsRelationManager::class,
            SettingsRelationManager::class,
            VerificationsRelationManager::class,
        ];
    }

    public static function getPages(): array
    {
        return [
            'index' => ListBusinesses::route('/'),
            'view' => ViewBusiness::route('/{record}'),
        ];
    }
}
