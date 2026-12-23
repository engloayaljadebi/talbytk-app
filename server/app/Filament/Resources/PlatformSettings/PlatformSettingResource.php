<?php

declare(strict_types=1);

namespace App\Filament\Resources\PlatformSettings;

use App\Filament\Resources\PlatformSettings\Pages\ManagePlatformSettings;
use App\Models\PlatformSetting;
use App\Models\User;
use App\Services\Platform\PlatformSettingsService;
use Filament\Actions\Action;
use Filament\Facades\Filament;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Notifications\Notification;
use Filament\Resources\Resource;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\IconColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Table;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\Gate;
use Illuminate\Validation\ValidationException;
use JsonException;

final class PlatformSettingResource extends Resource
{
    protected static ?string $model = PlatformSetting::class;

    protected static string|\UnitEnum|null $navigationGroup = 'إدارة القطاعات والكتالوج';

    protected static string|\BackedEnum|null $navigationIcon = Heroicon::OutlinedAdjustmentsHorizontal;

    protected static ?int $navigationSort = 1;

    protected static ?string $navigationLabel = 'إعدادات المنصة العامة';

    protected static ?string $modelLabel = 'إعداد منصة';

    protected static ?string $pluralModelLabel = 'إعدادات المنصة العامة';

    public static function canViewAny(): bool
    {
        $user = Filament::auth()->user();

        return $user instanceof User
            && Gate::forUser($user)->allows('manage_platform_settings');
    }

    public static function canView(Model $record): bool
    {
        return $record instanceof PlatformSetting && self::canViewAny();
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

        return parent::getEloquentQuery();
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('key')
            ->columns([
                TextColumn::make('key')
                    ->label('المفتاح')
                    ->searchable()
                    ->sortable()
                    ->copyable(),

                TextColumn::make('value_type')
                    ->label('النوع')
                    ->badge()
                    ->color('info'),

                TextColumn::make('value_json')
                    ->label('القيمة الافتراضية')
                    ->formatStateUsing(fn (mixed $state): string => self::formatDisplayValue($state)),

                IconColumn::make('is_overridable_by_category')
                    ->label('تخصيص القطاع')
                    ->boolean(),

                IconColumn::make('is_overridable_by_business')
                    ->label('تخصيص النشاط')
                    ->boolean(),

                TextColumn::make('description')
                    ->label('الوصف')
                    ->limit(50)
                    ->placeholder('—'),

                TextColumn::make('updated_at')
                    ->label('آخر تحديث')
                    ->dateTime()
                    ->sortable(),
            ])
            ->filters([
                SelectFilter::make('value_type')
                    ->label('نوع القيمة')
                    ->options([
                        'boolean' => 'boolean',
                        'integer' => 'integer',
                        'decimal' => 'decimal',
                        'string' => 'string',
                        'array' => 'array',
                        'object' => 'object',
                    ]),
            ])
            ->recordActions([
                Action::make('editSetting')
                    ->label('تعديل')
                    ->icon('heroicon-o-pencil-square')
                    ->color('primary')
                    ->visible(fn (): bool => self::canViewAny())
                    ->authorize(fn (PlatformSetting $record): bool => self::canView($record))
                    ->fillForm(fn (PlatformSetting $record): array => [
                        'raw_value' => self::encodeFormValue($record->value_type, $record->value_json),
                        'is_overridable_by_category' => $record->is_overridable_by_category,
                        'is_overridable_by_business' => $record->is_overridable_by_business,
                    ])
                    ->schema([
                        TextInput::make('raw_value')
                            ->label('القيمة الجديدة')
                            ->helperText('استخدم true/false للـ boolean، ورقماً للـ integer/decimal، وJSON للـ array/object.')
                            ->required(),

                        Toggle::make('is_overridable_by_category')
                            ->label('السماح بالتخصيص على مستوى فئة النشاط'),

                        Toggle::make('is_overridable_by_business')
                            ->label('السماح بالتخصيص على مستوى النشاط التجاري'),

                        Textarea::make('reason')
                            ->label('سبب التعديل (اختياري)')
                            ->rows(2)
                            ->maxLength(500),
                    ])
                    ->action(function (PlatformSetting $record, array $data, Action $action): void {
                        $actor = Filament::auth()->user();
                        abort_unless($actor instanceof User && Gate::forUser($actor)->allows('manage_platform_settings'), 403);

                        try {
                            $parsed = self::parseFormValue($record->value_type, (string) ($data['raw_value'] ?? ''));

                            app(PlatformSettingsService::class)->updatePlatformSetting(
                                actor: $actor,
                                key: $record->key,
                                value: $parsed,
                                overridableByCategory: (bool) ($data['is_overridable_by_category'] ?? false),
                                overridableByBusiness: (bool) ($data['is_overridable_by_business'] ?? false),
                                reason: isset($data['reason']) && trim((string) $data['reason']) !== ''
                                    ? trim((string) $data['reason'])
                                    : null,
                            );

                            Notification::make()
                                ->success()
                                ->title('تم تحديث إعداد المنصة بنجاح')
                                ->send();
                        } catch (ValidationException $exception) {
                            $messages = $exception->errors();
                            $first = reset($messages);
                            Notification::make()
                                ->danger()
                                ->title('تعذر تحديث الإعداد')
                                ->body(is_array($first) ? (string) reset($first) : $exception->getMessage())
                                ->send();
                            $action->halt();
                        } catch (AuthorizationException $exception) {
                            Notification::make()
                                ->danger()
                                ->title('غير مصرح بتنفيذ العملية')
                                ->body($exception->getMessage())
                                ->send();
                            $action->halt();
                        }
                    }),
            ])
            ->toolbarActions([]);
    }

    public static function getPages(): array
    {
        return [
            'index' => ManagePlatformSettings::route('/'),
        ];
    }

    public static function formatDisplayValue(mixed $value): string
    {
        if (is_bool($value)) {
            return $value ? 'true' : 'false';
        }

        if (is_scalar($value) || $value === null) {
            return $value === null ? 'null' : (string) $value;
        }

        return (string) json_encode($value, JSON_UNESCAPED_UNICODE);
    }

    public static function encodeFormValue(string $type, mixed $value): string
    {
        return match ($type) {
            'boolean' => $value ? 'true' : 'false',
            'array', 'object' => (string) json_encode($value, JSON_UNESCAPED_UNICODE),
            default => (string) $value,
        };
    }

    public static function parseFormValue(string $type, string $raw): mixed
    {
        $trimmed = trim($raw);

        return match ($type) {
            'boolean' => match (strtolower($trimmed)) {
                'true', '1' => true,
                'false', '0' => false,
                default => throw ValidationException::withMessages(['raw_value' => 'يجب إدخال true أو false.']),
            },
            'integer' => preg_match('/^-?\d+$/', $trimmed) === 1
                ? (int) $trimmed
                : throw ValidationException::withMessages(['raw_value' => 'يجب إدخال عدد صحيح.']),
            'decimal' => is_numeric($trimmed)
                ? (float) $trimmed
                : throw ValidationException::withMessages(['raw_value' => 'يجب إدخال قيمة عشرية صالحة.']),
            'string' => $trimmed,
            'array', 'object' => self::decodeJson($trimmed),
            default => throw ValidationException::withMessages(['raw_value' => 'نوع القيمة غير مدعوم.']),
        };
    }

    private static function decodeJson(string $raw): mixed
    {
        try {
            return json_decode($raw, true, 512, JSON_THROW_ON_ERROR);
        } catch (JsonException) {
            throw ValidationException::withMessages(['raw_value' => 'صيغة JSON غير صالحة.']);
        }
    }
}
