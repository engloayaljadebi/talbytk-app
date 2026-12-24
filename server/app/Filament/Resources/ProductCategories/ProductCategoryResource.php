<?php

declare(strict_types=1);

namespace App\Filament\Resources\ProductCategories;

use App\Filament\Resources\ProductCategories\Pages\ManageProductCategories;
use App\Models\BusinessCategory;
use App\Models\ProductCategory;
use App\Models\User;
use App\Services\Platform\ProductCategoryService;
use Filament\Actions\Action;
use Filament\Facades\Filament;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Notifications\Notification;
use Filament\Resources\Resource;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\IconColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Filters\TernaryFilter;
use Filament\Tables\Table;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\Gate;
use Illuminate\Validation\ValidationException;

final class ProductCategoryResource extends Resource
{
    protected static ?string $model = ProductCategory::class;

    protected static string|\UnitEnum|null $navigationGroup = 'إدارة القطاعات والكتالوج';

    protected static string|\BackedEnum|null $navigationIcon = Heroicon::OutlinedSquares2x2;

    protected static ?int $navigationSort = 2;

    protected static ?string $navigationLabel = 'تصنيفات المنتجات';

    protected static ?string $modelLabel = 'تصنيف منتج';

    protected static ?string $pluralModelLabel = 'تصنيفات المنتجات';

    public static function canViewAny(): bool
    {
        $user = Filament::auth()->user();

        return $user instanceof User
            && Gate::forUser($user)->allows('manage_product_catalog_schema');
    }

    public static function canView(Model $record): bool
    {
        return $record instanceof ProductCategory && self::canViewAny();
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
            ->with(['businessCategory', 'parent'])
            ->withCount(['products', 'children']);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('sort_order')
            ->columns([
                TextColumn::make('name_ar')
                    ->label('اسم التصنيف')
                    ->searchable()
                    ->sortable(),

                TextColumn::make('code')
                    ->label('الرمز')
                    ->searchable(),

                TextColumn::make('businessCategory.name_ar')
                    ->label('قطاع النشاط')
                    ->placeholder('عام (كل الأنشطة)')
                    ->badge()
                    ->color(fn (ProductCategory $record): string => $record->business_category_id === null ? 'success' : 'info'),

                TextColumn::make('parent.name_ar')
                    ->label('التصنيف الأب')
                    ->placeholder('تصنيف رئيسي'),

                IconColumn::make('is_active')
                    ->label('نشط')
                    ->boolean(),

                TextColumn::make('products_count')
                    ->label('المنتجات')
                    ->alignCenter()
                    ->sortable(),

                TextColumn::make('sort_order')
                    ->label('الترتيب')
                    ->sortable(),
            ])
            ->filters([
                SelectFilter::make('business_category_id')
                    ->label('قطاع النشاط')
                    ->options(fn (): array => BusinessCategory::query()
                        ->orderBy('sort_order')
                        ->orderBy('name_ar')
                        ->pluck('name_ar', 'id')
                        ->all()),

                TernaryFilter::make('is_active')
                    ->label('الحالة')
                    ->trueLabel('نشط فقط')
                    ->falseLabel('معطل فقط'),
            ])
            ->recordActions([
                Action::make('editCategory')
                    ->label('تعديل')
                    ->icon('heroicon-o-pencil-square')
                    ->visible(fn (): bool => self::canViewAny())
                    ->authorize(fn (ProductCategory $record): bool => self::canView($record))
                    ->fillForm(fn (ProductCategory $record): array => [
                        'name_ar' => $record->name_ar,
                        'sort_order' => $record->sort_order,
                    ])
                    ->schema([
                        TextInput::make('name_ar')
                            ->label('اسم التصنيف')
                            ->required()
                            ->minLength(2)
                            ->maxLength(150),
                        TextInput::make('sort_order')
                            ->label('الترتيب')
                            ->numeric()
                            ->minValue(0)
                            ->required(),
                    ])
                    ->action(function (ProductCategory $record, array $data, Action $action): void {
                        $actor = Filament::auth()->user();
                        abort_unless($actor instanceof User && Gate::forUser($actor)->allows('manage_product_catalog_schema'), 403);

                        try {
                            app(ProductCategoryService::class)->update($actor, $record, [
                                'name_ar' => $data['name_ar'],
                                'sort_order' => (int) $data['sort_order'],
                            ]);

                            Notification::make()->success()->title('تم تحديث التصنيف بنجاح')->send();
                        } catch (ValidationException|AuthorizationException $exception) {
                            self::notifyFailure($exception);
                            $action->halt();
                        }
                    }),

                Action::make('moveCategory')
                    ->label('نقل')
                    ->icon('heroicon-o-arrows-right-left')
                    ->visible(fn (): bool => self::canViewAny())
                    ->authorize(fn (ProductCategory $record): bool => self::canView($record))
                    ->fillForm(fn (ProductCategory $record): array => [
                        'parent_id' => $record->parent_id,
                    ])
                    ->schema([
                        Select::make('parent_id')
                            ->label('التصنيف الأب (نفس النطاق فقط)')
                            ->placeholder('تصنيف رئيسي')
                            ->options(fn (ProductCategory $record): array => ProductCategory::query()
                                ->when(
                                    $record->business_category_id === null,
                                    fn (Builder $q) => $q->whereNull('business_category_id'),
                                    fn (Builder $q) => $q->where('business_category_id', $record->business_category_id),
                                )
                                ->whereKeyNot($record->id)
                                ->where('is_active', true)
                                ->orderBy('sort_order')
                                ->orderBy('name_ar')
                                ->pluck('name_ar', 'id')
                                ->all())
                            ->searchable(),
                    ])
                    ->action(function (ProductCategory $record, array $data, Action $action): void {
                        $actor = Filament::auth()->user();
                        abort_unless($actor instanceof User && Gate::forUser($actor)->allows('manage_product_catalog_schema'), 403);

                        try {
                            app(ProductCategoryService::class)->move(
                                $actor,
                                $record,
                                ! empty($data['parent_id']) ? (string) $data['parent_id'] : null,
                            );

                            Notification::make()->success()->title('تم نقل التصنيف بنجاح')->send();
                        } catch (ValidationException|AuthorizationException $exception) {
                            self::notifyFailure($exception);
                            $action->halt();
                        }
                    }),

                Action::make('toggleActive')
                    ->label(fn (ProductCategory $record): string => $record->is_active ? 'تعطيل' : 'تفعيل')
                    ->color(fn (ProductCategory $record): string => $record->is_active ? 'danger' : 'success')
                    ->requiresConfirmation()
                    ->visible(fn (): bool => self::canViewAny())
                    ->authorize(fn (ProductCategory $record): bool => self::canView($record))
                    ->action(function (ProductCategory $record, Action $action): void {
                        $actor = Filament::auth()->user();
                        abort_unless($actor instanceof User && Gate::forUser($actor)->allows('manage_product_catalog_schema'), 403);

                        try {
                            app(ProductCategoryService::class)->setActive(
                                $actor,
                                $record,
                                ! $record->is_active,
                            );

                            Notification::make()->success()->title('تم تحديث حالة التصنيف بنجاح')->send();
                        } catch (ValidationException|AuthorizationException $exception) {
                            self::notifyFailure($exception);
                            $action->halt();
                        }
                    }),

                Action::make('deleteUnused')
                    ->label('حذف')
                    ->icon('heroicon-o-trash')
                    ->color('danger')
                    ->requiresConfirmation()
                    ->modalHeading('حذف تصنيف منتج غير مستخدم')
                    ->modalDescription('لا يمكن الحذف إلا إذا كان التصنيف فارغاً تماماً (بدون فروع أو منتجات أو خصائص).')
                    ->visible(fn (ProductCategory $record): bool => self::canView($record)
                        && (int) ($record->products_count ?? 0) === 0
                        && (int) ($record->children_count ?? 0) === 0)
                    ->authorize(fn (ProductCategory $record): bool => self::canView($record))
                    ->action(function (ProductCategory $record, Action $action): void {
                        $actor = Filament::auth()->user();
                        abort_unless($actor instanceof User && Gate::forUser($actor)->allows('manage_product_catalog_schema'), 403);

                        try {
                            app(ProductCategoryService::class)->deleteUnused($actor, $record);

                            Notification::make()->success()->title('تم حذف التصنيف غير المستخدم بنجاح')->send();
                        } catch (ValidationException|AuthorizationException $exception) {
                            self::notifyFailure($exception);
                            $action->halt();
                        }
                    }),
            ])
            ->toolbarActions([]);
    }

    public static function getPages(): array
    {
        return [
            'index' => ManageProductCategories::route('/'),
        ];
    }

    public static function notifyFailure(ValidationException|AuthorizationException $exception): void
    {
        $body = $exception->getMessage();
        if ($exception instanceof ValidationException) {
            $messages = $exception->errors();
            $first = reset($messages);
            $body = is_array($first) ? (string) reset($first) : $body;
        }

        Notification::make()
            ->danger()
            ->title('تعذر تنفيذ العملية')
            ->body($body)
            ->send();
    }
}
