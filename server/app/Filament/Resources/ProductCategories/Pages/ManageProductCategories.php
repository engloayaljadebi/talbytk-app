<?php

declare(strict_types=1);

namespace App\Filament\Resources\ProductCategories\Pages;

use App\Filament\Resources\ProductCategories\ProductCategoryResource;
use App\Models\BusinessCategory;
use App\Models\ProductCategory;
use App\Models\User;
use App\Services\Platform\ProductCategoryService;
use Filament\Actions\Action;
use Filament\Facades\Filament;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Notifications\Notification;
use Filament\Resources\Pages\ManageRecords;
use Filament\Schemas\Components\Utilities\Get;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Support\Facades\Gate;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;

final class ManageProductCategories extends ManageRecords
{
    protected static string $resource = ProductCategoryResource::class;

    protected function getHeaderActions(): array
    {
        return [
            Action::make('createCategory')
                ->label('إضافة تصنيف منتج')
                ->icon('heroicon-o-plus')
                ->color('primary')
                ->visible(fn (): bool => ProductCategoryResource::canViewAny())
                ->authorize(fn (): bool => ProductCategoryResource::canViewAny())
                ->schema([
                    Select::make('business_category_id')
                        ->label('قطاع النشاط التجاري (اختياري)')
                        ->placeholder('عام — مشترك ويظهر في كل الأنشطة')
                        ->helperText('اتركه فارغاً ليظهر هذا التصنيف تلقائياً في جميع الأنشطة بدون تكرار.')
                        ->nullable()
                        ->live()
                        ->options(fn (): array => BusinessCategory::query()
                            ->where('is_active', true)
                            ->orderBy('sort_order')
                            ->orderBy('name_ar')
                            ->pluck('name_ar', 'id')
                            ->all()),

                    Select::make('parent_id')
                        ->label('التصنيف الأب (اختياري)')
                        ->placeholder('تصنيف رئيسي')
                        ->options(function (Get $get): array {
                            $sectorId = $get('business_category_id');
                            $isSector = is_string($sectorId) && $sectorId !== '';

                            return ProductCategory::query()
                                ->when(
                                    $isSector,
                                    fn ($q) => $q->where('business_category_id', $sectorId),
                                    fn ($q) => $q->whereNull('business_category_id'),
                                )
                                ->where('is_active', true)
                                ->orderBy('sort_order')
                                ->orderBy('name_ar')
                                ->pluck('name_ar', 'id')
                                ->all();
                        }),

                    TextInput::make('code')
                        ->label('الرمز البرمجي (اختياري)')
                        ->helperText('اتركه فارغاً ليتم توليده تلقائياً، أو أدخل أحرفاً إنجليزية صغيرة وأرقاماً وشرطة سفلية.')
                        ->maxLength(80),

                    TextInput::make('name_ar')
                        ->label('اسم التصنيف بالعربية')
                        ->required()
                        ->minLength(2)
                        ->maxLength(150),

                    TextInput::make('sort_order')
                        ->label('الترتيب')
                        ->numeric()
                        ->minValue(0)
                        ->default(0),

                    Toggle::make('is_active')
                        ->label('نشط')
                        ->default(true),
                ])
                ->action(function (array $data, Action $action): void {
                    $actor = Filament::auth()->user();
                    abort_unless($actor instanceof User && Gate::forUser($actor)->allows('manage_product_catalog_schema'), 403);

                    $sectorId = $data['business_category_id'] ?? null;
                    $sector = is_string($sectorId) && $sectorId !== ''
                        ? BusinessCategory::query()->findOrFail($sectorId)
                        : null;

                    try {
                        $rawCode = trim((string) ($data['code'] ?? ''));
                        if ($rawCode === '') {
                            do {
                                $rawCode = 'pcat_'.strtolower(Str::random(8));
                            } while (ProductCategory::query()
                                ->when(
                                    $sector !== null,
                                    fn ($q) => $q->where('business_category_id', $sector->id),
                                    fn ($q) => $q->whereNull('business_category_id'),
                                )
                                ->where('code', $rawCode)
                                ->exists());
                        }

                        app(ProductCategoryService::class)->create($actor, $sector, [
                            'code' => $rawCode,
                            'name_ar' => $data['name_ar'],
                            'parent_id' => ! empty($data['parent_id']) ? (string) $data['parent_id'] : null,
                            'sort_order' => (int) ($data['sort_order'] ?? 0),
                            'is_active' => (bool) ($data['is_active'] ?? true),
                        ]);

                        Notification::make()->success()->title('تم إنشاء تصنيف المنتج بنجاح')->send();
                    } catch (ValidationException|AuthorizationException $exception) {
                        ProductCategoryResource::notifyFailure($exception);
                        $action->halt();
                    }
                }),
        ];
    }
}
