<?php

declare(strict_types=1);

namespace App\Filament\Resources\Products;

use App\Filament\Resources\Products\Pages\ListProducts;
use App\Filament\Resources\Products\Pages\ViewProduct;
use App\Filament\Resources\Products\RelationManagers\AttributeValuesRelationManager;
use App\Models\Product;
use App\Models\ProductCategory;
use App\Models\User;
use App\Services\Platform\AdminProductModerationService;
use Filament\Actions\Action;
use Filament\Actions\ViewAction;
use Filament\Facades\Filament;
use Filament\Infolists\Components\TextEntry;
use Filament\Notifications\Notification;
use Filament\Resources\Resource;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\IconColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Filters\TernaryFilter;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\Gate;
use Symfony\Component\HttpKernel\Exception\ConflictHttpException;

final class ProductResource extends Resource
{
    protected static ?string $model = Product::class;

    protected static string|\UnitEnum|null $navigationGroup = 'الأنشطة والتجارة';

    protected static string|\BackedEnum|null $navigationIcon = Heroicon::OutlinedCube;

    protected static ?int $navigationSort = 2;

    protected static ?string $navigationLabel = 'المنتجات';

    protected static ?string $modelLabel = 'منتج';

    protected static ?string $pluralModelLabel = 'المنتجات';

    public static function canViewAny(): bool
    {
        $user = Filament::auth()->user();

        return $user instanceof User
            && Gate::forUser($user)->allows('viewProducts');
    }

    public static function canView(Model $record): bool
    {
        return $record instanceof Product && self::canViewAny();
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

        return parent::getEloquentQuery()->with(['supplier', 'productCategory']);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('created_at', 'desc')
            ->columns([
                TextColumn::make('name')
                    ->label('اسم المنتج')
                    ->searchable()
                    ->sortable(),

                TextColumn::make('supplier.name')
                    ->label('المورد')
                    ->searchable()
                    ->placeholder('—'),

                TextColumn::make('category')
                    ->label('الفئة')
                    ->searchable()
                    ->badge(),

                TextColumn::make('productCategory.name_ar')
                    ->label('التصنيف الهيكلي')
                    ->badge()
                    ->color('info')
                    ->placeholder('—'),

                TextColumn::make('brand')
                    ->label('العلامة التجارية')
                    ->searchable()
                    ->placeholder('—')
                    ->toggleable(),

                TextColumn::make('price')
                    ->label('السعر')
                    ->numeric(decimalPlaces: 2)
                    ->sortable(),

                TextColumn::make('quantity')
                    ->label('الكمية')
                    ->sortable()
                    ->alignCenter(),

                IconColumn::make('is_available')
                    ->label('متاح')
                    ->boolean()
                    ->sortable(),

                TextColumn::make('version')
                    ->label('الإصدار')
                    ->alignCenter()
                    ->toggleable(isToggledHiddenByDefault: true),

                TextColumn::make('created_at')
                    ->label('تاريخ الإضافة')
                    ->dateTime()
                    ->sortable(),
            ])
            ->filters([
                TernaryFilter::make('is_available')
                    ->label('حالة التوفر')
                    ->trueLabel('متاح فقط')
                    ->falseLabel('مخفي / غير متاح'),

                SelectFilter::make('category')
                    ->label('الفئة')
                    ->options(fn (): array => Product::query()
                        ->whereNotNull('category')
                        ->where('category', '!=', '')
                        ->distinct()
                        ->orderBy('category')
                        ->pluck('category', 'category')
                        ->all()),

                SelectFilter::make('product_category_id')
                    ->label('التصنيف الهيكلي')
                    ->options(fn (): array => ProductCategory::query()
                        ->orderBy('sort_order')
                        ->orderBy('name_ar')
                        ->pluck('name_ar', 'id')
                        ->all()),
            ])
            ->recordActions([
                ViewAction::make()->label('عرض'),

                Action::make('toggleAvailability')
                    ->label(fn (Product $record): string => $record->is_available ? 'إخفاء المنتج' : 'إظهار المنتج')
                    ->color(fn (Product $record): string => $record->is_available ? 'warning' : 'success')
                    ->requiresConfirmation()
                    ->authorize(function (): bool {
                        $user = Filament::auth()->user();

                        return $user instanceof User
                            && Gate::forUser($user)->allows('moderateProducts');
                    })
                    ->action(function (Product $record): void {
                        $admin = Filament::auth()->user();
                        abort_unless($admin instanceof User, 403);

                        $targetState = ! (bool) $record->is_available;

                        try {
                            app(AdminProductModerationService::class)
                                ->setAvailability(
                                    $admin,
                                    $record,
                                    $targetState,
                                    (int) $record->version,
                                );
                        } catch (ConflictHttpException $exception) {
                            Notification::make()
                                ->title('تعذر تنفيذ الإجراء')
                                ->body($exception->getMessage())
                                ->danger()
                                ->send();

                            return;
                        }

                        Notification::make()
                            ->title($targetState ? 'تم إظهار المنتج' : 'تم إخفاء المنتج')
                            ->success()
                            ->send();
                    }),
            ])
            ->toolbarActions([]);
    }

    public static function infolist(Schema $schema): Schema
    {
        return $schema->components([
            Section::make('تفاصيل المنتج')
                ->schema([
                    TextEntry::make('name')->label('اسم المنتج'),
                    TextEntry::make('supplier.name')->label('المورد'),
                    TextEntry::make('category')->label('الفئة')->badge(),
                    TextEntry::make('productCategory.name_ar')->label('التصنيف الهيكلي')->badge()->color('info')->placeholder('غير مرتبط'),
                    TextEntry::make('brand')->label('العلامة التجارية')->placeholder('غير محدد'),
                    TextEntry::make('price')->label('السعر')->numeric(decimalPlaces: 2),
                    TextEntry::make('quantity')->label('الكمية'),
                    TextEntry::make('is_available')
                        ->label('الحالة')
                        ->badge()
                        ->formatStateUsing(fn (bool $state): string => $state ? 'متاح' : 'مخفي / غير متاح')
                        ->color(fn (bool $state): string => $state ? 'success' : 'warning'),
                    TextEntry::make('version')->label('رقم الإصدار (Optimistic Lock)'),
                    TextEntry::make('description')->label('الوصف')->placeholder('لا يوجد وصف')->columnSpanFull(),
                ])
                ->columns(2),
        ]);
    }

    public static function getRelations(): array
    {
        return [
            AttributeValuesRelationManager::class,
        ];
    }

    public static function getPages(): array
    {
        return [
            'index' => ListProducts::route('/'),
            'view' => ViewProduct::route('/{record}'),
        ];
    }
}
