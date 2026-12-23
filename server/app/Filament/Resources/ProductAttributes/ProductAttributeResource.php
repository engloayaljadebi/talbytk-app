<?php

declare(strict_types=1);

namespace App\Filament\Resources\ProductAttributes;

use App\Filament\Resources\ProductAttributes\Pages\ManageProductAttributes;
use App\Models\BusinessCategory;
use App\Models\ProductAttribute;
use App\Models\User;
use App\Services\Platform\ProductAttributeService;
use Filament\Actions\Action;
use Filament\Facades\Filament;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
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

final class ProductAttributeResource extends Resource
{
    protected static ?string $model = ProductAttribute::class;

    protected static string|\UnitEnum|null $navigationGroup = 'إدارة القطاعات والكتالوج';

    protected static string|\BackedEnum|null $navigationIcon = Heroicon::OutlinedListBullet;

    protected static ?int $navigationSort = 3;

    protected static ?string $navigationLabel = 'خصائص المنتجات';

    protected static ?string $modelLabel = 'خاصية منتج';

    protected static ?string $pluralModelLabel = 'خصائص المنتجات';

    public static function canViewAny(): bool
    {
        $user = Filament::auth()->user();

        return $user instanceof User
            && Gate::forUser($user)->allows('manage_product_catalog_schema');
    }

    public static function canView(Model $record): bool
    {
        return $record instanceof ProductAttribute && self::canViewAny();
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
            ->with(['businessCategory', 'productCategory'])
            ->withCount(['options', 'values']);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('sort_order')
            ->columns([
                TextColumn::make('name_ar')
                    ->label('اسم الخاصية')
                    ->searchable()
                    ->sortable(),

                TextColumn::make('code')
                    ->label('الرمز')
                    ->searchable(),

                TextColumn::make('data_type')
                    ->label('النوع')
                    ->badge()
                    ->color('info'),

                TextColumn::make('businessCategory.name_ar')
                    ->label('القطاع')
                    ->placeholder('عام لجميع القطاعات'),

                TextColumn::make('productCategory.name_ar')
                    ->label('تصنيف المنتج')
                    ->placeholder('كل تصنيفات القطاع'),

                IconColumn::make('is_required')
                    ->label('إلزامية')
                    ->boolean(),

                IconColumn::make('is_filterable')
                    ->label('قابلة للفلترة')
                    ->boolean(),

                IconColumn::make('is_active')
                    ->label('نشطة')
                    ->boolean(),

                TextColumn::make('options_count')
                    ->label('الخيارات')
                    ->alignCenter(),

                TextColumn::make('values_count')
                    ->label('الاستخدام')
                    ->alignCenter(),
            ])
            ->filters([
                SelectFilter::make('business_category_id')
                    ->label('قطاع النشاط')
                    ->options(fn (): array => BusinessCategory::query()
                        ->orderBy('sort_order')
                        ->orderBy('name_ar')
                        ->pluck('name_ar', 'id')
                        ->all()),

                SelectFilter::make('data_type')
                    ->label('نوع الخاصية')
                    ->options([
                        'text' => 'نص (text)',
                        'integer' => 'عدد صحيح (integer)',
                        'decimal' => 'عشري (decimal)',
                        'boolean' => 'منطقي (boolean)',
                        'select' => 'اختيار مفرد (select)',
                        'multi_select' => 'اختيار متعدد (multi_select)',
                    ]),

                TernaryFilter::make('is_active')
                    ->label('الحالة'),
            ])
            ->recordActions([
                Action::make('editAttribute')
                    ->label('تعديل')
                    ->icon('heroicon-o-pencil-square')
                    ->visible(fn (): bool => self::canViewAny())
                    ->authorize(fn (ProductAttribute $record): bool => self::canView($record))
                    ->fillForm(fn (ProductAttribute $record): array => [
                        'name_ar' => $record->name_ar,
                        'unit' => $record->unit,
                        'is_required' => $record->is_required,
                        'is_filterable' => $record->is_filterable,
                        'sort_order' => $record->sort_order,
                        'is_active' => $record->is_active,
                    ])
                    ->schema([
                        TextInput::make('name_ar')->label('اسم الخاصية')->required()->minLength(2)->maxLength(150),
                        TextInput::make('unit')->label('الوحدة (اختياري)')->maxLength(30),
                        TextInput::make('sort_order')->label('الترتيب')->numeric()->minValue(0)->required(),
                        Toggle::make('is_required')->label('إلزامية'),
                        Toggle::make('is_filterable')->label('قابلة للفلترة'),
                        Toggle::make('is_active')->label('نشطة'),
                    ])
                    ->action(function (ProductAttribute $record, array $data, Action $action): void {
                        $actor = Filament::auth()->user();
                        abort_unless($actor instanceof User && Gate::forUser($actor)->allows('manage_product_catalog_schema'), 403);

                        try {
                            app(ProductAttributeService::class)->updateAttribute($actor, $record, [
                                'name_ar' => $data['name_ar'],
                                'unit' => $data['unit'] ?: null,
                                'sort_order' => (int) $data['sort_order'],
                                'is_required' => (bool) ($data['is_required'] ?? false),
                                'is_filterable' => (bool) ($data['is_filterable'] ?? false),
                                'is_active' => (bool) ($data['is_active'] ?? true),
                            ]);

                            Notification::make()->success()->title('تم تحديث الخاصية بنجاح')->send();
                        } catch (ValidationException|AuthorizationException $exception) {
                            self::notifyFailure($exception);
                            $action->halt();
                        }
                    }),

                Action::make('addOption')
                    ->label('إضافة خيار')
                    ->icon('heroicon-o-plus-circle')
                    ->color('success')
                    ->visible(fn (ProductAttribute $record): bool => self::canViewAny()
                        && in_array($record->data_type, ['select', 'multi_select'], true))
                    ->authorize(fn (ProductAttribute $record): bool => self::canView($record))
                    ->schema([
                        TextInput::make('code')->label('رمز الخيار')->required()->maxLength(80),
                        TextInput::make('label_ar')->label('اسم الخيار بالعربية')->required()->maxLength(150),
                        TextInput::make('sort_order')->label('الترتيب')->numeric()->minValue(0)->default(0),
                    ])
                    ->action(function (ProductAttribute $record, array $data, Action $action): void {
                        $actor = Filament::auth()->user();
                        abort_unless($actor instanceof User && Gate::forUser($actor)->allows('manage_product_catalog_schema'), 403);

                        try {
                            app(ProductAttributeService::class)->createOption($actor, $record, [
                                'code' => $data['code'],
                                'label_ar' => $data['label_ar'],
                                'sort_order' => (int) ($data['sort_order'] ?? 0),
                            ]);

                            Notification::make()->success()->title('تم إضافة الخيار بنجاح')->send();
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
            'index' => ManageProductAttributes::route('/'),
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
