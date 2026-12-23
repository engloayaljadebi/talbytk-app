<?php

declare(strict_types=1);

namespace App\Filament\Resources\Products\Pages;

use App\Filament\Resources\Products\ProductResource;
use App\Models\Product;
use App\Models\ProductCategory;
use App\Models\User;
use App\Services\Platform\AdminProductModerationService;
use Filament\Actions\Action;
use Filament\Facades\Filament;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Notifications\Notification;
use Filament\Resources\Pages\ViewRecord;
use Illuminate\Support\Facades\Gate;
use Illuminate\Validation\ValidationException;
use Symfony\Component\HttpKernel\Exception\ConflictHttpException;

final class ViewProduct extends ViewRecord
{
    protected static string $resource = ProductResource::class;

    protected function getHeaderActions(): array
    {
        return [
            Action::make('editProduct')
                ->label('تعديل المنتج')
                ->icon('heroicon-o-pencil-square')
                ->color('primary')
                ->visible(function (): bool {
                    $user = Filament::auth()->user();

                    return $user instanceof User && Gate::forUser($user)->allows('moderateProducts');
                })
                ->authorize(function (): bool {
                    $user = Filament::auth()->user();

                    return $user instanceof User && Gate::forUser($user)->allows('moderateProducts');
                })
                ->fillForm(function (): array {
                    /** @var Product $record */
                    $record = $this->getRecord();

                    return [
                        'name' => $record->name,
                        'description' => $record->description,
                        'brand' => $record->brand,
                        'price' => $record->price,
                        'quantity' => $record->quantity,
                        'is_available' => (bool) $record->is_available,
                        'product_category_id' => $record->product_category_id,
                    ];
                })
                ->schema([
                    TextInput::make('name')->label('اسم المنتج')->required()->minLength(2)->maxLength(200),
                    Select::make('product_category_id')
                        ->label('تصنيف المنتج (ضمن قطاع المورد فقط)')
                        ->placeholder('بدون تصنيف هيكلي')
                        ->options(function (): array {
                            /** @var Product $record */
                            $record = $this->getRecord();
                            $sectorId = $record->supplier()->first()?->categories()->value('business_categories.id');
                            if ($sectorId === null) {
                                return [];
                            }

                            return ProductCategory::query()
                                ->where('business_category_id', $sectorId)
                                ->where('is_active', true)
                                ->orderBy('sort_order')
                                ->orderBy('name_ar')
                                ->pluck('name_ar', 'id')
                                ->all();
                        })
                        ->searchable(),
                    TextInput::make('brand')->label('العلامة التجارية')->maxLength(150),
                    TextInput::make('price')->label('السعر')->numeric()->required()->minValue(0.01),
                    TextInput::make('quantity')->label('الكمية')->numeric()->integer()->required()->minValue(0),
                    Toggle::make('is_available')->label('متاح للعرض')->required(),
                    Textarea::make('description')->label('الوصف')->rows(3)->maxLength(5000),
                    Textarea::make('reason')->label('سبب التعديل (اختياري)')->rows(2)->maxLength(500),
                ])
                ->action(function (array $data, Action $action): void {
                    $actor = Filament::auth()->user();
                    abort_unless($actor instanceof User && Gate::forUser($actor)->allows('moderateProducts'), 403);

                    /** @var Product $record */
                    $record = $this->getRecord();

                    try {
                        app(AdminProductModerationService::class)->updateProduct(
                            admin: $actor,
                            target: $record,
                            input: [
                                'name' => $data['name'],
                                'description' => $data['description'] ?? null,
                                'brand' => $data['brand'] ?? null,
                                'price' => $data['price'],
                                'quantity' => (int) $data['quantity'],
                                'is_available' => (bool) ($data['is_available'] ?? false),
                                'product_category_id' => ! empty($data['product_category_id']) ? (string) $data['product_category_id'] : null,
                            ],
                            expectedVersion: (int) $record->version,
                            reason: isset($data['reason']) && trim((string) $data['reason']) !== ''
                                ? trim((string) $data['reason'])
                                : null,
                        );

                        $this->refreshFormData(['name', 'description', 'brand', 'price', 'quantity', 'is_available', 'product_category_id', 'version']);

                        Notification::make()->success()->title('تم تحديث بيانات المنتج بنجاح')->send();
                    } catch (ConflictHttpException|ValidationException $exception) {
                        $body = $exception->getMessage();
                        if ($exception instanceof ValidationException) {
                            $messages = $exception->errors();
                            $first = reset($messages);
                            $body = is_array($first) ? (string) reset($first) : $body;
                        }

                        Notification::make()->danger()->title('تعذر تحديث المنتج')->body($body)->send();
                        $action->halt();
                    }
                }),
        ];
    }
}
