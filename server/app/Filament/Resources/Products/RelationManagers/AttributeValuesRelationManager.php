<?php

declare(strict_types=1);

namespace App\Filament\Resources\Products\RelationManagers;

use App\Filament\Resources\Products\ProductResource;
use App\Models\Product;
use App\Models\ProductAttribute;
use App\Models\ProductAttributeOption;
use App\Models\ProductAttributeValue;
use App\Models\User;
use App\Services\Platform\AdminAuditLogService;
use App\Services\Platform\ProductAttributeService;
use Filament\Actions\Action;
use Filament\Facades\Filament;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Notifications\Notification;
use Filament\Resources\RelationManagers\RelationManager;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\Gate;
use Illuminate\Validation\ValidationException;

final class AttributeValuesRelationManager extends RelationManager
{
    protected static string $relationship = 'attributeValues';

    protected static ?string $title = 'خصائص المنتج الديناميكية';

    public static function canViewForRecord(Model $ownerRecord, string $pageClass): bool
    {
        return ProductResource::canView($ownerRecord);
    }

    public function table(Table $table): Table
    {
        return $table
            ->modifyQueryUsing(fn (Builder $query): Builder => $query->with(['attribute', 'option']))
            ->columns([
                TextColumn::make('attribute.name_ar')->label('الخاصية')->searchable(),
                TextColumn::make('attribute.code')->label('الرمز'),
                TextColumn::make('attribute.data_type')->label('النوع')->badge()->color('info'),
                TextColumn::make('resolved_value')
                    ->label('القيمة')
                    ->state(fn (ProductAttributeValue $record): string => match (true) {
                        $record->value_text !== null => $record->value_text,
                        $record->value_number !== null => rtrim(rtrim((string) $record->value_number, '0'), '.'),
                        $record->value_boolean !== null => $record->value_boolean ? 'نعم (true)' : 'لا (false)',
                        $record->option_id !== null => (string) ($record->option?->label_ar ?? $record->option_id),
                        $record->multi_option_ids !== null => implode(', ', $record->multi_option_ids),
                        default => '—',
                    }),
                TextColumn::make('attribute.unit')->label('الوحدة')->placeholder('—'),
            ])
            ->headerActions([
                Action::make('setAttributeValue')
                    ->label('تعيين / تحديث خاصية')
                    ->icon('heroicon-o-plus-circle')
                    ->color('primary')
                    ->visible(fn (): bool => $this->canModerate())
                    ->authorize(fn (): bool => $this->canModerate())
                    ->schema([
                        Select::make('attribute_id')
                            ->label('الخاصية')
                            ->required()
                            ->live()
                            ->options(function (): array {
                                /** @var Product $product */
                                $product = $this->getOwnerRecord();
                                $sectorId = $product->supplier()->first()?->categories()->value('business_categories.id');

                                return ProductAttribute::query()
                                    ->where('is_active', true)
                                    ->where(function (Builder $query) use ($sectorId, $product): void {
                                        $query
                                            ->where(fn (Builder $q) => $q
                                                ->whereNull('business_category_id')
                                                ->whereNull('product_category_id'));

                                        if ($sectorId !== null) {
                                            $query->orWhere(fn (Builder $q) => $q
                                                ->where('business_category_id', $sectorId)
                                                ->whereNull('product_category_id'));

                                            if ($product->product_category_id !== null) {
                                                $query->orWhere(fn (Builder $q) => $q
                                                    ->where('business_category_id', $sectorId)
                                                    ->where('product_category_id', $product->product_category_id));
                                            }
                                        }
                                    })
                                    ->orderBy('sort_order')
                                    ->orderBy('name_ar')
                                    ->pluck('name_ar', 'id')
                                    ->all();
                            }),

                        TextInput::make('raw_value')
                            ->label('القيمة')
                            ->helperText('لنص/رقم/منطقي (true/false)؛ أو اختر من القائمة للـ select.')
                            ->visible(function (Get $get): bool {
                                $attr = ProductAttribute::query()->find($get('attribute_id'));

                                return $attr === null || ! in_array($attr->data_type, ['select', 'multi_select'], true);
                            }),

                        Select::make('option_id')
                            ->label('الخيار')
                            ->visible(function (Get $get): bool {
                                $attr = ProductAttribute::query()->find($get('attribute_id'));

                                return $attr?->data_type === 'select';
                            })
                            ->options(function (Get $get): array {
                                $attrId = $get('attribute_id');
                                if (! is_string($attrId) || $attrId === '') {
                                    return [];
                                }

                                return ProductAttributeOption::query()
                                    ->where('attribute_id', $attrId)
                                    ->where('is_active', true)
                                    ->orderBy('sort_order')
                                    ->pluck('label_ar', 'id')
                                    ->all();
                            }),

                        Select::make('multi_option_ids')
                            ->label('الخيارات')
                            ->multiple()
                            ->visible(function (Get $get): bool {
                                $attr = ProductAttribute::query()->find($get('attribute_id'));

                                return $attr?->data_type === 'multi_select';
                            })
                            ->options(function (Get $get): array {
                                $attrId = $get('attribute_id');
                                if (! is_string($attrId) || $attrId === '') {
                                    return [];
                                }

                                return ProductAttributeOption::query()
                                    ->where('attribute_id', $attrId)
                                    ->where('is_active', true)
                                    ->orderBy('sort_order')
                                    ->pluck('label_ar', 'id')
                                    ->all();
                            }),
                    ])
                    ->action(function (array $data, Action $action): void {
                        $actor = Filament::auth()->user();
                        abort_unless($actor instanceof User && Gate::forUser($actor)->allows('moderateProducts'), 403);

                        /** @var Product $product */
                        $product = $this->getOwnerRecord();
                        $attribute = ProductAttribute::query()->findOrFail($data['attribute_id']);

                        try {
                            $value = match ($attribute->data_type) {
                                'select' => (string) ($data['option_id'] ?? ''),
                                'multi_select' => array_values(array_map('strval', (array) ($data['multi_option_ids'] ?? []))),
                                'boolean' => match (strtolower(trim((string) ($data['raw_value'] ?? '')))) {
                                    'true', '1' => true,
                                    'false', '0' => false,
                                    default => throw ValidationException::withMessages(['raw_value' => 'يجب إدخال true أو false.']),
                                },
                                'integer' => preg_match('/^-?\d+$/', trim((string) ($data['raw_value'] ?? ''))) === 1
                                    ? (int) trim((string) $data['raw_value'])
                                    : throw ValidationException::withMessages(['raw_value' => 'يجب إدخال عدد صحيح.']),
                                'decimal' => is_numeric(trim((string) ($data['raw_value'] ?? '')))
                                    ? (float) trim((string) $data['raw_value'])
                                    : throw ValidationException::withMessages(['raw_value' => 'يجب إدخال قيمة رقمية صالحة.']),
                                default => trim((string) ($data['raw_value'] ?? '')),
                            };

                            $saved = app(ProductAttributeService::class)->setProductValue($product, $attribute, $value);

                            app(AdminAuditLogService::class)->record(
                                actor: $actor,
                                action: 'product_attribute_value.set_by_admin',
                                targetType: ProductAttributeValue::class,
                                targetId: (string) $saved->id,
                                outcome: 'succeeded',
                                changes: ['after' => ['product_id' => $product->id, 'attribute_id' => $attribute->id]],
                                allowedKeys: ['product_id', 'attribute_id'],
                                businessId: (string) $product->supplier_id,
                            );

                            Notification::make()->success()->title('تم حفظ قيمة الخاصية بنجاح')->send();
                        } catch (ValidationException $exception) {
                            $messages = $exception->errors();
                            $first = reset($messages);
                            Notification::make()
                                ->danger()
                                ->title('تعذر حفظ قيمة الخاصية')
                                ->body(is_array($first) ? (string) reset($first) : $exception->getMessage())
                                ->send();
                            $action->halt();
                        }
                    }),
            ])
            ->recordActions([])
            ->toolbarActions([]);
    }

    private function canModerate(): bool
    {
        $user = Filament::auth()->user();

        return $user instanceof User
            && Gate::forUser($user)->allows('moderateProducts');
    }
}
