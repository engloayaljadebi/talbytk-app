<?php

declare(strict_types=1);

namespace App\Filament\Resources\Businesses\RelationManagers;

use App\Filament\Resources\Businesses\BusinessResource;
use App\Filament\Resources\PlatformSettings\PlatformSettingResource;
use App\Models\Business;
use App\Models\BusinessSetting;
use App\Models\PlatformSetting;
use App\Models\User;
use App\Services\Platform\EffectiveSettingsResolver;
use App\Services\Platform\PlatformSettingsService;
use Filament\Actions\Action;
use Filament\Facades\Filament;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\TextInput;
use Filament\Notifications\Notification;
use Filament\Resources\RelationManagers\RelationManager;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\Gate;
use Illuminate\Validation\ValidationException;

final class SettingsRelationManager extends RelationManager
{
    protected static string $relationship = 'settings';

    protected static ?string $title = 'إعدادات النشاط الخاصة';

    public static function canViewForRecord(Model $ownerRecord, string $pageClass): bool
    {
        return BusinessResource::canView($ownerRecord);
    }

    public function table(Table $table): Table
    {
        return $table
            ->modifyQueryUsing(fn (Builder $query): Builder => $query->with('definition'))
            ->defaultSort('setting_key')
            ->columns([
                TextColumn::make('setting_key')
                    ->label('المفتاح')
                    ->searchable()
                    ->sortable(),

                TextColumn::make('definition.value_type')
                    ->label('النوع')
                    ->badge()
                    ->color('info'),

                TextColumn::make('value_json')
                    ->label('القيمة المخصصة')
                    ->formatStateUsing(fn (mixed $state): string => PlatformSettingResource::formatDisplayValue($state)),

                TextColumn::make('effective_value')
                    ->label('القيمة الفعلية / المصدر')
                    ->state(function (BusinessSetting $record): string {
                        /** @var Business $business */
                        $business = $this->getOwnerRecord();
                        $resolved = app(EffectiveSettingsResolver::class)->resolve($record->setting_key, business: $business);
                        $value = PlatformSettingResource::formatDisplayValue($resolved['value']);
                        $sourceLabel = match ($resolved['source']) {
                            'business' => 'تخصيص النشاط',
                            'business_category' => 'تخصيص القطاع',
                            default => 'افتراضي المنصة',
                        };

                        return "{$value} ({$sourceLabel})";
                    }),

                TextColumn::make('updated_at')
                    ->label('آخر تحديث')
                    ->dateTime()
                    ->sortable(),
            ])
            ->headerActions([
                Action::make('setBusinessSetting')
                    ->label('تخصيص إعداد')
                    ->icon('heroicon-o-adjustments-horizontal')
                    ->color('primary')
                    ->visible(fn (): bool => $this->canManageBusinesses())
                    ->authorize(fn (): bool => $this->canManageBusinesses())
                    ->schema([
                        Select::make('setting_key')
                            ->label('الإعداد (القابلة للتخصيص للنشاط فقط)')
                            ->required()
                            ->options(function (): array {
                                /** @var Business $business */
                                $business = $this->getOwnerRecord();

                                return PlatformSetting::query()
                                    ->where('is_overridable_by_business', true)
                                    ->orderBy('key')
                                    ->get()
                                    ->mapWithKeys(function (PlatformSetting $setting) use ($business): array {
                                        $resolved = app(EffectiveSettingsResolver::class)->resolve($setting->key, business: $business);
                                        $val = PlatformSettingResource::formatDisplayValue($resolved['value']);
                                        $source = match ($resolved['source']) {
                                            'business' => 'مخصص للنشاط',
                                            'business_category' => 'موروث من القطاع',
                                            default => 'افتراضي المنصة',
                                        };

                                        return [$setting->key => "{$setting->key} [{$source}: {$val}]"];
                                    })
                                    ->all();
                            }),

                        TextInput::make('raw_value')
                            ->label('القيمة المخصصة الجديدة')
                            ->helperText('أدخل true/false للـ boolean، ورقماً للـ integer/decimal، وJSON للـ array/object.')
                            ->required(),

                        Textarea::make('reason')
                            ->label('سبب التخصيص (اختياري)')
                            ->rows(2)
                            ->maxLength(500),
                    ])
                    ->action(function (array $data, Action $action): void {
                        $actor = Filament::auth()->user();
                        abort_unless($actor instanceof User && Gate::forUser($actor)->allows('manage_businesses'), 403);

                        /** @var Business $business */
                        $business = $this->getOwnerRecord();
                        $definition = PlatformSetting::query()->where('key', $data['setting_key'] ?? '')->first();

                        try {
                            if ($definition === null) {
                                throw ValidationException::withMessages(['setting_key' => 'الإعداد المحدد غير موجود.']);
                            }

                            $parsed = PlatformSettingResource::parseFormValue(
                                $definition->value_type,
                                (string) ($data['raw_value'] ?? ''),
                            );

                            app(PlatformSettingsService::class)->setBusinessOverride(
                                actor: $actor,
                                business: $business,
                                key: $definition->key,
                                value: $parsed,
                                reason: $this->nullableTrimmed($data['reason'] ?? null),
                            );

                            Notification::make()->success()->title('تم حفظ تخصيص إعداد النشاط بنجاح')->send();
                        } catch (ValidationException|AuthorizationException $exception) {
                            $this->notifyFailure($exception);
                            $action->halt();
                        }
                    }),
            ])
            ->recordActions([
                Action::make('removeBusinessSetting')
                    ->label('إزالة التخصيص')
                    ->icon('heroicon-o-arrow-uturn-left')
                    ->color('danger')
                    ->requiresConfirmation()
                    ->visible(fn (): bool => $this->canManageBusinesses())
                    ->authorize(fn (): bool => $this->canManageBusinesses())
                    ->schema([
                        Textarea::make('reason')
                            ->label('سبب الإزالة (اختياري)')
                            ->rows(2)
                            ->maxLength(500),
                    ])
                    ->action(function (BusinessSetting $record, array $data, Action $action): void {
                        $actor = Filament::auth()->user();
                        abort_unless($actor instanceof User && Gate::forUser($actor)->allows('manage_businesses'), 403);

                        /** @var Business $business */
                        $business = $this->getOwnerRecord();

                        try {
                            app(PlatformSettingsService::class)->removeBusinessOverride(
                                actor: $actor,
                                business: $business,
                                key: $record->setting_key,
                                reason: $this->nullableTrimmed($data['reason'] ?? null),
                            );

                            Notification::make()->success()->title('تمت إزالة التخصيص والعودة للقيمة الموروثة')->send();
                        } catch (ValidationException|AuthorizationException $exception) {
                            $this->notifyFailure($exception);
                            $action->halt();
                        }
                    }),
            ])
            ->toolbarActions([]);
    }

    private function canManageBusinesses(): bool
    {
        $user = Filament::auth()->user();

        return $user instanceof User
            && Gate::forUser($user)->allows('manage_businesses');
    }

    private function nullableTrimmed(mixed $value): ?string
    {
        if (! is_string($value)) {
            return null;
        }

        $trimmed = trim($value);

        return $trimmed !== '' ? $trimmed : null;
    }

    private function notifyFailure(ValidationException|AuthorizationException $exception): void
    {
        $body = $exception->getMessage();
        if ($exception instanceof ValidationException) {
            $messages = $exception->errors();
            $first = reset($messages);
            $body = is_array($first) ? (string) reset($first) : $body;
        }

        Notification::make()->danger()->title('تعذر تنفيذ العملية')->body($body)->send();
    }
}
