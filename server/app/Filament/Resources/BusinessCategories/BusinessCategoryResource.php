<?php

namespace App\Filament\Resources\BusinessCategories;

use App\Filament\Resources\BusinessCategories\Pages\ManageBusinessCategories;
use App\Filament\Resources\PlatformSettings\PlatformSettingResource;
use App\Models\BusinessCategory;
use App\Models\PlatformSetting;
use App\Models\User;
use App\Services\Business\BusinessCategoryManagementService;
use App\Services\Platform\EffectiveSettingsResolver;
use App\Services\Platform\PlatformSettingsService;
use Filament\Actions\Action;
use Filament\Facades\Filament;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Notifications\Notification;
use Filament\Resources\Resource;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Filters\TernaryFilter;
use Filament\Tables\Table;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\Gate;
use Illuminate\Validation\ValidationException;

final class BusinessCategoryResource extends Resource
{
    protected static ?string $model = BusinessCategory::class;

    protected static string|\UnitEnum|null $navigationGroup = 'الأنشطة والتجارة';

    protected static string|\BackedEnum|null $navigationIcon = Heroicon::OutlinedTag;

    protected static ?int $navigationSort = 3;

    protected static ?string $navigationLabel = 'فئات الأنشطة';

    protected static ?string $modelLabel = 'فئة نشاط';

    protected static ?string $pluralModelLabel = 'فئات الأنشطة التجارية';

    public static function canViewAny(): bool
    {
        $user = Filament::auth()->user();

        return $user instanceof User
            && Gate::forUser($user)->allows('manageBusinessCategories');
    }

    public static function canView(Model $record): bool
    {
        return $record instanceof BusinessCategory
            && self::canViewAny();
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
            ->with('parent')
            ->withCount(['businesses', 'children']);
    }

    public static function parentOptions(): array
    {
        return BusinessCategory::query()
            ->where('is_active', true)
            ->whereDoesntHave('businesses')
            ->orderBy('sort_order')
            ->orderBy('name_ar')
            ->pluck('name_ar', 'id')
            ->all();
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('sort_order')
            ->columns([
                TextColumn::make('name_ar')
                    ->label('اسم الفئة')
                    ->searchable()
                    ->sortable(),

                TextColumn::make('code')
                    ->label('رمز الفئة')
                    ->searchable(),

                TextColumn::make('parent.name_ar')
                    ->label('الفئة الرئيسية')
                    ->placeholder('فئة رئيسية'),

                TextColumn::make('is_active')
                    ->label('الحالة')
                    ->badge()
                    ->formatStateUsing(
                        fn (bool $state): string => $state ? 'نشطة' : 'معطلة'
                    )
                    ->color(
                        fn (bool $state): string => $state ? 'success' : 'danger'
                    ),

                TextColumn::make('businesses_count')
                    ->label('الأنشطة المرتبطة')
                    ->sortable()
                    ->alignCenter(),

                TextColumn::make('children_count')
                    ->label('الفروع')
                    ->sortable()
                    ->alignCenter()
                    ->toggleable(isToggledHiddenByDefault: true),

                TextColumn::make('sort_order')
                    ->label('الترتيب')
                    ->sortable(),
            ])
            ->filters([
                TernaryFilter::make('is_active')
                    ->label('حالة الفئة')
                    ->trueLabel('نشطة فقط')
                    ->falseLabel('معطلة فقط'),

                SelectFilter::make('parent_id')
                    ->label('الفئة الرئيسية')
                    ->options(fn (): array => BusinessCategory::query()
                        ->whereNull('parent_id')
                        ->orderBy('sort_order')
                        ->orderBy('name_ar')
                        ->pluck('name_ar', 'id')
                        ->all()),
            ])
            ->recordActions([
                Action::make('editCategory')
                    ->label('تعديل')
                    ->color('gray')
                    ->authorize(
                        fn (BusinessCategory $record): bool => self::canView($record)
                    )
                    ->fillForm(
                        fn (BusinessCategory $record): array => [
                            'name_ar' => $record->name_ar,
                            'sort_order' => $record->sort_order,
                            'is_active' => $record->is_active,
                        ]
                    )
                    ->schema([
                        TextInput::make('name_ar')
                            ->label('اسم الفئة بالعربية')
                            ->required()
                            ->minLength(2)
                            ->maxLength(150),

                        TextInput::make('sort_order')
                            ->label('ترتيب العرض')
                            ->numeric()
                            ->minValue(0)
                            ->required(),

                        Toggle::make('is_active')
                            ->label('الفئة نشطة'),
                    ])
                    ->action(function (
                        BusinessCategory $record,
                        array $data
                    ): void {
                        $admin = Filament::auth()->user();
                        abort_unless($admin instanceof User, 403);

                        app(BusinessCategoryManagementService::class)
                            ->update($admin, $record, $data);

                        Notification::make()
                            ->title('تم تحديث الفئة')
                            ->success()
                            ->send();
                    }),

                Action::make('moveCategory')
                    ->label('نقل الفئة')
                    ->color('gray')
                    ->authorize(
                        fn (BusinessCategory $record): bool => self::canView($record)
                    )
                    ->modalHeading('نقل الفئة إلى موقع آخر')
                    ->modalDescription(
                        'لا يمكن نقل الفئات المرتبطة بأنشطة تجارية.'
                    )
                    ->fillForm(
                        fn (BusinessCategory $record): array => [
                            'parent_id' => $record->parent_id,
                        ]
                    )
                    ->schema([
                        Select::make('parent_id')
                            ->label('الفئة الرئيسية الجديدة')
                            ->placeholder('بدون فئة رئيسية')
                            ->options(
                                fn (BusinessCategory $record): array => collect(self::parentOptions())
                                    ->except([$record->id])
                                    ->all()
                            )
                            ->searchable()
                            ->preload(),
                    ])
                    ->action(function (
                        BusinessCategory $record,
                        array $data
                    ): void {
                        $admin = Filament::auth()->user();
                        abort_unless($admin instanceof User, 403);

                        app(BusinessCategoryManagementService::class)
                            ->move(
                                $admin,
                                $record,
                                $data['parent_id'] ?? null
                            );

                        Notification::make()
                            ->title('تم نقل الفئة')
                            ->success()
                            ->send();
                    }),

                Action::make('manageCategorySettings')
                    ->label('إعدادات القطاع')
                    ->icon('heroicon-o-adjustments-horizontal')
                    ->color('info')
                    ->visible(function (): bool {
                        $user = Filament::auth()->user();

                        return $user instanceof User
                            && Gate::forUser($user)->allows('manage_product_catalog_schema');
                    })
                    ->authorize(function (): bool {
                        $user = Filament::auth()->user();

                        return $user instanceof User
                            && Gate::forUser($user)->allows('manage_product_catalog_schema');
                    })
                    ->modalHeading(fn (BusinessCategory $record): string => "تخصيص إعدادات قطاع: {$record->name_ar}")
                    ->schema([
                        Select::make('setting_key')
                            ->label('الإعداد (القابلة للتخصيص فقط)')
                            ->required()
                            ->options(fn (BusinessCategory $record): array => PlatformSetting::query()
                                ->where('is_overridable_by_category', true)
                                ->orderBy('key')
                                ->get()
                                ->mapWithKeys(function (PlatformSetting $setting) use ($record): array {
                                    $resolved = app(EffectiveSettingsResolver::class)->resolve($setting->key, category: $record);
                                    $tag = $resolved['is_overridden'] ? 'مخصص' : 'موروث';
                                    $val = PlatformSettingResource::formatDisplayValue($resolved['value']);

                                    return [$setting->key => "{$setting->key} [{$tag}: {$val}]"];
                                })
                                ->all()),

                        TextInput::make('raw_value')
                            ->label('القيمة المخصصة الجديدة')
                            ->helperText('اتركها كما يناسب نوع الإعداد (true/false، رقم، نص، أو JSON).')
                            ->required(),

                        Textarea::make('reason')
                            ->label('سبب التخصيص (اختياري)')
                            ->rows(2)
                            ->maxLength(500),
                    ])
                    ->action(function (BusinessCategory $record, array $data, Action $action): void {
                        $actor = Filament::auth()->user();
                        abort_unless($actor instanceof User && Gate::forUser($actor)->allows('manage_product_catalog_schema'), 403);

                        $definition = PlatformSetting::query()->where('key', $data['setting_key'] ?? '')->first();

                        try {
                            if ($definition === null) {
                                throw ValidationException::withMessages(['setting_key' => 'الإعداد المحدد غير موجود.']);
                            }

                            $parsed = PlatformSettingResource::parseFormValue($definition->value_type, (string) ($data['raw_value'] ?? ''));

                            app(PlatformSettingsService::class)->setCategoryOverride(
                                actor: $actor,
                                category: $record,
                                key: $definition->key,
                                value: $parsed,
                                reason: isset($data['reason']) && trim((string) $data['reason']) !== ''
                                    ? trim((string) $data['reason'])
                                    : null,
                            );

                            Notification::make()->success()->title('تم حفظ تخصيص إعداد القطاع بنجاح')->send();
                        } catch (ValidationException|AuthorizationException $exception) {
                            $body = $exception->getMessage();
                            if ($exception instanceof ValidationException) {
                                $messages = $exception->errors();
                                $first = reset($messages);
                                $body = is_array($first) ? (string) reset($first) : $body;
                            }

                            Notification::make()->danger()->title('تعذر حفظ إعداد القطاع')->body($body)->send();
                            $action->halt();
                        }
                    }),

                Action::make('deleteUnused')
                    ->label('حذف')
                    ->icon('heroicon-o-trash')
                    ->color('danger')
                    ->requiresConfirmation()
                    ->modalHeading('حذف فئة نشاط غير مستخدمة')
                    ->modalDescription('لا يمكن الحذف إلا إذا كانت الفئة فارغة تماماً (بدون فروع أو أنشطة أو إعدادات أو تصنيفات منتجات).')
                    ->visible(fn (BusinessCategory $record): bool => self::canView($record)
                        && (int) ($record->businesses_count ?? 0) === 0
                        && (int) ($record->children_count ?? 0) === 0)
                    ->authorize(fn (BusinessCategory $record): bool => self::canView($record))
                    ->schema([
                        Textarea::make('reason')
                            ->label('سبب الحذف (اختياري)')
                            ->rows(2)
                            ->maxLength(500),
                    ])
                    ->action(function (BusinessCategory $record, array $data, Action $action): void {
                        $actor = Filament::auth()->user();
                        abort_unless($actor instanceof User && Gate::forUser($actor)->allows('manageBusinessCategories'), 403);

                        try {
                            app(BusinessCategoryManagementService::class)->deleteUnused(
                                $actor,
                                $record,
                                isset($data['reason']) && trim((string) $data['reason']) !== ''
                                    ? trim((string) $data['reason'])
                                    : null,
                            );

                            Notification::make()->success()->title('تم حذف الفئة غير المستخدمة بنجاح')->send();
                        } catch (ValidationException|AuthorizationException $exception) {
                            $body = $exception->getMessage();
                            if ($exception instanceof ValidationException) {
                                $messages = $exception->errors();
                                $first = reset($messages);
                                $body = is_array($first) ? (string) reset($first) : $body;
                            }

                            Notification::make()->danger()->title('تعذر حذف الفئة')->body($body)->send();
                            $action->halt();
                        }
                    }),
            ])
            ->toolbarActions([]);
    }

    public static function getPages(): array
    {
        return [
            'index' => ManageBusinessCategories::route('/'),
        ];
    }
}
