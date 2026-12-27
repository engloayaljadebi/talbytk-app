<?php

declare(strict_types=1);

namespace App\Filament\Resources\Businesses\RelationManagers;

use App\Filament\Resources\Businesses\BusinessResource;
use App\Models\Business;
use App\Models\BusinessLocation;
use App\Models\User;
use App\Services\Platform\AdminBusinessManagementService;
use App\Support\GovernorateNormalizer;
use App\Support\Platform\PlatformActionContext;
use Filament\Actions\Action;
use Filament\Facades\Filament;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\TextInput;
use Filament\Notifications\Notification;
use Filament\Resources\RelationManagers\RelationManager;
use Filament\Schemas\Components\Component;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Tables\Columns\IconColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\Gate;
use Illuminate\Validation\ValidationException;

final class LocationsRelationManager extends RelationManager
{
    protected static string $relationship = 'locations';

    protected static ?string $title = 'المواقع والفروع';

    public static function canViewForRecord(Model $ownerRecord, string $pageClass): bool
    {
        return BusinessResource::canView($ownerRecord);
    }

    public function table(Table $table): Table
    {
        return $table
            ->columns([
                TextColumn::make('name')->label('اسم الموقع')->searchable(),
                TextColumn::make('type')
                    ->label('النوع')
                    ->formatStateUsing(fn (string $state): string => match ($state) {
                        'store' => 'متجر',
                        'branch' => 'فرع',
                        'warehouse' => 'مخزن',
                        'office' => 'مكتب',
                        default => $state,
                    }),
                TextColumn::make('administrative_area')->label('المحافظة')->placeholder('—'),
                TextColumn::make('locality')->label('المدينة')->placeholder('—'),
                TextColumn::make('district')->label('المديرية / الحي')->placeholder('—'),
                IconColumn::make('is_primary')->label('رئيسي')->boolean(),
                TextColumn::make('status')
                    ->label('الحالة')
                    ->badge()
                    ->formatStateUsing(fn (string $state): string => match ($state) {
                        'active' => 'نشط',
                        'temporarily_closed' => 'مغلق مؤقتاً',
                        'closed' => 'مغلق',
                        default => $state,
                    })
                    ->color(fn (string $state): string => match ($state) {
                        'active' => 'success',
                        'temporarily_closed' => 'warning',
                        'closed' => 'danger',
                        default => 'gray',
                    }),
            ])
            ->headerActions([
                Action::make('createLocation')
                    ->label('إضافة موقع')
                    ->icon('heroicon-o-plus')
                    ->color('primary')
                    ->visible(fn (): bool => $this->canManageLocations())
                    ->authorize(fn (): bool => $this->canManageLocations())
                    ->schema($this->locationFormSchema(creating: true))
                    ->action(function (array $data, Action $action): void {
                        $actor = $this->requirePermission('manage_business_locations');
                        /** @var Business $business */
                        $business = $this->getOwnerRecord();

                        $context = new PlatformActionContext(
                            actor: $actor,
                            ability: 'manage_business_locations',
                            businessId: (string) $business->id,
                            reason: $this->nullableTrimmed($data['reason'] ?? null),
                            source: 'filament_admin',
                        );

                        try {
                            app(AdminBusinessManagementService::class)->createLocation($context, $business, $data);

                            Notification::make()
                                ->success()
                                ->title('تم إضافة الموقع بنجاح')
                                ->send();
                        } catch (ValidationException $exception) {
                            $this->notifyError('تعذر إضافة الموقع', $this->firstErrorMessage($exception));
                            $action->halt();
                        } catch (AuthorizationException $exception) {
                            $this->notifyError('غير مصرح بتنفيذ العملية', $exception->getMessage());
                            $action->halt();
                        }
                    }),
            ])
            ->recordActions([
                Action::make('editLocation')
                    ->label('تعديل')
                    ->icon('heroicon-o-pencil-square')
                    ->visible(fn (): bool => $this->canManageLocations())
                    ->authorize(fn (): bool => $this->canManageLocations())
                    ->fillForm(fn (BusinessLocation $record): array => [
                        'name' => $record->name,
                        'type' => $record->type,
                        'timezone' => $record->timezone,
                        'country_code' => $record->country_code,
                        'administrative_area' => $record->administrative_area,
                        'locality' => $record->locality,
                        'district' => $record->district,
                        'street_address' => $record->street_address,
                        'address_notes' => $record->address_notes,
                        'status' => $record->status,
                    ])
                    ->schema($this->locationFormSchema(creating: false))
                    ->action(function (BusinessLocation $record, array $data, Action $action): void {
                        $actor = $this->requirePermission('manage_business_locations');
                        /** @var Business $business */
                        $business = $this->getOwnerRecord();

                        $context = new PlatformActionContext(
                            actor: $actor,
                            ability: 'manage_business_locations',
                            businessId: (string) $business->id,
                            reason: $this->nullableTrimmed($data['reason'] ?? null),
                            source: 'filament_admin',
                        );

                        try {
                            app(AdminBusinessManagementService::class)->updateLocation($context, $business, $record, $data);

                            Notification::make()
                                ->success()
                                ->title('تم تحديث الموقع بنجاح')
                                ->send();
                        } catch (ValidationException $exception) {
                            $this->notifyError('تعذر تحديث الموقع', $this->firstErrorMessage($exception));
                            $action->halt();
                        } catch (AuthorizationException $exception) {
                            $this->notifyError('غير مصرح بتنفيذ العملية', $exception->getMessage());
                            $action->halt();
                        }
                    }),

                Action::make('setPrimaryLocation')
                    ->label('تعيين كرئيسي')
                    ->icon('heroicon-o-star')
                    ->color('success')
                    ->visible(fn (BusinessLocation $record): bool => $this->canManageLocations()
                        && ! $record->is_primary
                        && $record->status === 'active')
                    ->authorize(fn (): bool => $this->canManageLocations())
                    ->schema([
                        Textarea::make('reason')
                            ->label('سبب التعيين (اختياري)')
                            ->rows(2)
                            ->maxLength(500),
                    ])
                    ->requiresConfirmation()
                    ->modalHeading('تعيين الموقع كرئيسي')
                    ->action(function (BusinessLocation $record, array $data, Action $action): void {
                        $actor = $this->requirePermission('manage_business_locations');
                        /** @var Business $business */
                        $business = $this->getOwnerRecord();

                        $context = new PlatformActionContext(
                            actor: $actor,
                            ability: 'manage_business_locations',
                            businessId: (string) $business->id,
                            reason: $this->nullableTrimmed($data['reason'] ?? null),
                            source: 'filament_admin',
                        );

                        try {
                            app(AdminBusinessManagementService::class)->setPrimaryLocation($context, $business, $record);

                            Notification::make()
                                ->success()
                                ->title('تم تعيين الموقع الرئيسي بنجاح')
                                ->send();
                        } catch (ValidationException $exception) {
                            $this->notifyError('تعذر تعيين الموقع الرئيسي', $this->firstErrorMessage($exception));
                            $action->halt();
                        } catch (AuthorizationException $exception) {
                            $this->notifyError('غير مصرح بتنفيذ العملية', $exception->getMessage());
                            $action->halt();
                        }
                    }),
            ])
            ->toolbarActions([]);
    }

    /** @return list<Component> */
    private function locationFormSchema(bool $creating): array
    {
        return [
            TextInput::make('name')
                ->label('اسم الموقع')
                ->required($creating)
                ->minLength(2)
                ->maxLength(160),
            Select::make('type')
                ->label('النوع')
                ->required($creating)
                ->options([
                    'branch' => 'فرع',
                    'store' => 'متجر',
                    'warehouse' => 'مخزن',
                    'office' => 'مكتب',
                ]),
            TextInput::make('timezone')
                ->label('المنطقة الزمنية')
                ->default('Asia/Aden')
                ->required($creating)
                ->maxLength(64),
            TextInput::make('country_code')
                ->label('رمز الدولة (حرفان)')
                ->default('YE')
                ->required($creating)
                ->length(2)
                ->live(),
            Select::make('administrative_area')
                ->label('المحافظة')
                ->searchable()
                ->options(function (?BusinessLocation $record, ?string $state): array {
                    $options = GovernorateNormalizer::options();
                    $current = is_string($state) && trim($state) !== ''
                        ? trim($state)
                        : ($record?->administrative_area !== null ? trim($record->administrative_area) : '');

                    if ($current !== '' && ! array_key_exists($current, $options)) {
                        $options = [$current => $current.' (قيمة قديمة غير معتمدة)'] + $options;
                    }

                    return $options;
                })
                ->placeholder('اختر المحافظة')
                ->visible(fn (Get $get): bool => GovernorateNormalizer::isYemen(
                    is_string($get('country_code')) ? $get('country_code') : null,
                ))
                ->dehydrated(fn (Get $get): bool => GovernorateNormalizer::isYemen(
                    is_string($get('country_code')) ? $get('country_code') : null,
                )),
            TextInput::make('administrative_area')
                ->label('المحافظة')
                ->maxLength(160)
                ->visible(fn (Get $get): bool => ! GovernorateNormalizer::isYemen(
                    is_string($get('country_code')) ? $get('country_code') : null,
                ))
                ->dehydrated(fn (Get $get): bool => ! GovernorateNormalizer::isYemen(
                    is_string($get('country_code')) ? $get('country_code') : null,
                )),
            TextInput::make('locality')
                ->label('المدينة')
                ->maxLength(160),
            TextInput::make('district')
                ->label('المديرية / الحي')
                ->maxLength(160),
            TextInput::make('street_address')
                ->label('الشارع / العنوان')
                ->maxLength(300),
            Select::make('status')
                ->label('الحالة')
                ->default('active')
                ->options([
                    'active' => 'نشط',
                    'temporarily_closed' => 'مغلق مؤقتاً',
                    'closed' => 'مغلق',
                ]),
            Textarea::make('address_notes')
                ->label('ملاحظات العنوان')
                ->rows(2)
                ->maxLength(2000),
            Textarea::make('reason')
                ->label('سبب العملية (اختياري)')
                ->rows(2)
                ->maxLength(500),
        ];
    }

    private function canManageLocations(): bool
    {
        $user = Filament::auth()->user();

        return $user instanceof User
            && Gate::forUser($user)->allows('manage_business_locations');
    }

    private function requirePermission(string $permission): User
    {
        $actor = Filament::auth()->user();
        abort_unless($actor instanceof User && Gate::forUser($actor)->allows($permission), 403);

        return $actor;
    }

    private function nullableTrimmed(mixed $value): ?string
    {
        if (! is_string($value)) {
            return null;
        }

        $trimmed = trim($value);

        return $trimmed !== '' ? $trimmed : null;
    }

    private function notifyError(string $title, string $body): void
    {
        Notification::make()
            ->danger()
            ->title($title)
            ->body($body)
            ->send();
    }

    private function firstErrorMessage(ValidationException $exception): string
    {
        $messages = $exception->errors();
        $first = reset($messages);

        return is_array($first) ? (string) reset($first) : $exception->getMessage();
    }
}
