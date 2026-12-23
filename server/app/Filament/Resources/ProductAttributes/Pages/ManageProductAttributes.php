<?php

declare(strict_types=1);

namespace App\Filament\Resources\ProductAttributes\Pages;

use App\Filament\Resources\ProductAttributes\ProductAttributeResource;
use App\Models\BusinessCategory;
use App\Models\ProductCategory;
use App\Models\User;
use App\Services\Platform\ProductAttributeService;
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
use Illuminate\Validation\ValidationException;

final class ManageProductAttributes extends ManageRecords
{
    protected static string $resource = ProductAttributeResource::class;

    protected function getHeaderActions(): array
    {
        return [
            Action::make('createAttribute')
                ->label('إضافة خاصية منتج')
                ->icon('heroicon-o-plus')
                ->color('primary')
                ->visible(fn (): bool => ProductAttributeResource::canViewAny())
                ->authorize(fn (): bool => ProductAttributeResource::canViewAny())
                ->schema([
                    Select::make('business_category_id')
                        ->label('قطاع النشاط (اتركه فارغاً لخاصية عامة)')
                        ->placeholder('عام لجميع القطاعات')
                        ->live()
                        ->options(fn (): array => BusinessCategory::query()
                            ->where('is_active', true)
                            ->orderBy('sort_order')
                            ->orderBy('name_ar')
                            ->pluck('name_ar', 'id')
                            ->all()),

                    Select::make('product_category_id')
                        ->label('تصنيف المنتج (اختياري)')
                        ->placeholder('كل تصنيفات القطاع')
                        ->visible(fn (Get $get): bool => is_string($get('business_category_id')) && $get('business_category_id') !== '')
                        ->options(function (Get $get): array {
                            $sectorId = $get('business_category_id');
                            if (! is_string($sectorId) || $sectorId === '') {
                                return [];
                            }

                            return ProductCategory::query()
                                ->where('business_category_id', $sectorId)
                                ->where('is_active', true)
                                ->orderBy('sort_order')
                                ->orderBy('name_ar')
                                ->pluck('name_ar', 'id')
                                ->all();
                        }),

                    TextInput::make('code')->label('الرمز البرمجي')->required()->maxLength(80),
                    TextInput::make('name_ar')->label('اسم الخاصية بالعربية')->required()->minLength(2)->maxLength(150),

                    Select::make('data_type')
                        ->label('نوع القيمة')
                        ->required()
                        ->live()
                        ->options([
                            'text' => 'نص (text)',
                            'integer' => 'عدد صحيح (integer)',
                            'decimal' => 'عشري (decimal)',
                            'boolean' => 'منطقي (boolean)',
                            'select' => 'اختيار مفرد (select)',
                            'multi_select' => 'اختيار متعدد (multi_select)',
                        ]),

                    TextInput::make('unit')
                        ->label('الوحدة (مثل GB / mAh / inch)')
                        ->visible(fn (Get $get): bool => in_array($get('data_type'), ['integer', 'decimal', 'text'], true))
                        ->maxLength(30),

                    Toggle::make('is_required')->label('إلزامية')->default(false),
                    Toggle::make('is_filterable')->label('قابلة للفلترة')->default(false),
                    Toggle::make('is_active')->label('نشطة')->default(true),
                    TextInput::make('sort_order')->label('الترتيب')->numeric()->minValue(0)->default(0),
                ])
                ->action(function (array $data, Action $action): void {
                    $actor = Filament::auth()->user();
                    abort_unless($actor instanceof User && Gate::forUser($actor)->allows('manage_product_catalog_schema'), 403);

                    try {
                        app(ProductAttributeService::class)->createAttribute($actor, [
                            'business_category_id' => ! empty($data['business_category_id']) ? (string) $data['business_category_id'] : null,
                            'product_category_id' => ! empty($data['product_category_id']) ? (string) $data['product_category_id'] : null,
                            'code' => $data['code'],
                            'name_ar' => $data['name_ar'],
                            'data_type' => $data['data_type'],
                            'unit' => $data['unit'] ?? null,
                            'is_required' => (bool) ($data['is_required'] ?? false),
                            'is_filterable' => (bool) ($data['is_filterable'] ?? false),
                            'is_active' => (bool) ($data['is_active'] ?? true),
                            'sort_order' => (int) ($data['sort_order'] ?? 0),
                        ]);

                        Notification::make()->success()->title('تم إنشاء خاصية المنتج بنجاح')->send();
                    } catch (ValidationException|AuthorizationException $exception) {
                        ProductAttributeResource::notifyFailure($exception);
                        $action->halt();
                    }
                }),
        ];
    }
}
