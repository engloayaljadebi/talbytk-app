<?php

declare(strict_types=1);

namespace App\Filament\Resources\Businesses\RelationManagers;

use App\Filament\Resources\Businesses\BusinessResource;
use App\Models\Business;
use App\Models\User;
use App\Services\Platform\AdminBusinessManagementService;
use App\Support\Platform\PlatformActionContext;
use Filament\Actions\Action;
use Filament\Facades\Filament;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\TextInput;
use Filament\Notifications\Notification;
use Filament\Resources\RelationManagers\RelationManager;
use Filament\Tables\Columns\IconColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\Gate;
use Illuminate\Validation\ValidationException;

final class ContactsRelationManager extends RelationManager
{
    protected static string $relationship = 'contacts';

    protected static ?string $title = 'وسائل الاتصال';

    public static function canViewForRecord(Model $ownerRecord, string $pageClass): bool
    {
        return BusinessResource::canView($ownerRecord);
    }

    public function table(Table $table): Table
    {
        return $table
            ->columns([
                TextColumn::make('type')
                    ->label('النوع')
                    ->formatStateUsing(fn (string $state): string => match ($state) {
                        'phone' => 'هاتف',
                        'whatsapp' => 'واتساب',
                        'email' => 'بريد إلكتروني',
                        'website' => 'موقع إلكتروني',
                        default => $state,
                    }),
                TextColumn::make('value')->label('القيمة')->searchable(),
                TextColumn::make('label')->label('الوصف')->placeholder('—'),
                IconColumn::make('is_primary')->label('رئيسي')->boolean(),
                TextColumn::make('verified_at')->label('تاريخ التوثيق')->dateTime()->placeholder('غير موثق'),
            ])
            ->headerActions([
                Action::make('addContact')
                    ->label('إضافة وسيلة اتصال')
                    ->icon('heroicon-o-plus')
                    ->color('primary')
                    ->visible(fn (): bool => $this->canManageBusinesses())
                    ->authorize(fn (): bool => $this->canManageBusinesses())
                    ->schema([
                        Select::make('type')
                            ->label('النوع')
                            ->required()
                            ->options([
                                'phone' => 'هاتف',
                                'whatsapp' => 'واتساب',
                                'email' => 'بريد إلكتروني',
                                'website' => 'موقع إلكتروني',
                            ]),
                        TextInput::make('value')
                            ->label('القيمة')
                            ->required()
                            ->maxLength(500),
                        TextInput::make('label')
                            ->label('الوصف (اختياري)')
                            ->maxLength(120),
                        Textarea::make('reason')
                            ->label('سبب الإضافة (اختياري)')
                            ->rows(2)
                            ->maxLength(500),
                    ])
                    ->action(function (array $data, Action $action): void {
                        $actor = Filament::auth()->user();
                        abort_unless($actor instanceof User && Gate::forUser($actor)->allows('manage_businesses'), 403);

                        /** @var Business $business */
                        $business = $this->getOwnerRecord();

                        $context = new PlatformActionContext(
                            actor: $actor,
                            ability: 'manage_businesses',
                            businessId: (string) $business->id,
                            reason: isset($data['reason']) && trim((string) $data['reason']) !== ''
                                ? trim((string) $data['reason'])
                                : null,
                            source: 'filament_admin',
                        );

                        try {
                            app(AdminBusinessManagementService::class)->addContact($context, $business, [
                                'type' => $data['type'],
                                'value' => $data['value'],
                                'label' => $data['label'] ?? null,
                            ]);

                            Notification::make()
                                ->success()
                                ->title('تم إضافة وسيلة الاتصال بنجاح')
                                ->send();
                        } catch (ValidationException $exception) {
                            $messages = $exception->errors();
                            $first = reset($messages);

                            Notification::make()
                                ->danger()
                                ->title('تعذر إضافة وسيلة الاتصال')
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
            ->recordActions([])
            ->toolbarActions([]);
    }

    private function canManageBusinesses(): bool
    {
        $user = Filament::auth()->user();

        return $user instanceof User
            && Gate::forUser($user)->allows('manage_businesses');
    }
}
