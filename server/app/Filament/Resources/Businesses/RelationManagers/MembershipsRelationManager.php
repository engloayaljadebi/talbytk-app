<?php

declare(strict_types=1);

namespace App\Filament\Resources\Businesses\RelationManagers;

use App\Filament\Resources\Businesses\BusinessResource;
use App\Models\Business;
use App\Models\BusinessMembership;
use App\Models\BusinessRole;
use App\Models\User;
use App\Services\Platform\AdminBusinessManagementService;
use App\Support\Platform\PlatformActionContext;
use Filament\Actions\Action;
use Filament\Facades\Filament;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\Textarea;
use Filament\Notifications\Notification;
use Filament\Resources\RelationManagers\RelationManager;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\Gate;
use Illuminate\Validation\ValidationException;

final class MembershipsRelationManager extends RelationManager
{
    protected static string $relationship = 'memberships';

    protected static ?string $title = 'الأعضاء والأدوار';

    public static function canViewForRecord(Model $ownerRecord, string $pageClass): bool
    {
        return BusinessResource::canView($ownerRecord);
    }

    public function table(Table $table): Table
    {
        return $table
            ->modifyQueryUsing(fn (Builder $query): Builder => $query->with(['user', 'roles']))
            ->columns([
                TextColumn::make('user.display_name')->label('الاسم')->searchable(),
                TextColumn::make('user.username')->label('اسم المستخدم')->searchable(),
                TextColumn::make('roles.code')
                    ->label('الأدوار')
                    ->badge()
                    ->formatStateUsing(fn (string $state): string => match ($state) {
                        'owner' => 'مالك',
                        'manager' => 'مدير',
                        'staff' => 'موظف',
                        default => $state,
                    }),
                TextColumn::make('status')
                    ->label('الحالة')
                    ->badge()
                    ->formatStateUsing(fn (string $state): string => match ($state) {
                        'active' => 'نشط',
                        'suspended' => 'موقوف',
                        'left' => 'غادر',
                        default => $state,
                    })
                    ->color(fn (string $state): string => match ($state) {
                        'active' => 'success',
                        'suspended' => 'warning',
                        'left' => 'danger',
                        default => 'gray',
                    }),
                TextColumn::make('joined_at')->label('تاريخ الانضمام')->dateTime(),
            ])
            ->headerActions([])
            ->recordActions([
                Action::make('updateMembership')
                    ->label('إدارة العضوية')
                    ->icon('heroicon-o-user-group')
                    ->color('warning')
                    ->visible(fn (): bool => $this->canManageMemberships())
                    ->authorize(fn (): bool => $this->canManageMemberships())
                    ->fillForm(fn (BusinessMembership $record): array => [
                        'status' => $record->status,
                        'role_codes' => $record->roles()
                            ->where('business_roles.is_active', true)
                            ->pluck('business_roles.code')
                            ->all(),
                    ])
                    ->schema([
                        Select::make('status')
                            ->label('حالة العضوية')
                            ->required()
                            ->options([
                                'active' => 'نشط',
                                'suspended' => 'موقوف',
                                'left' => 'غادر',
                            ]),
                        Select::make('role_codes')
                            ->label('الأدوار التجارية')
                            ->multiple()
                            ->required()
                            ->options(fn (): array => BusinessRole::query()
                                ->where('is_active', true)
                                ->orderBy('code')
                                ->pluck('code', 'code')
                                ->mapWithKeys(fn (string $code): array => [
                                    $code => match ($code) {
                                        'owner' => 'مالك (owner)',
                                        'manager' => 'مدير (manager)',
                                        'staff' => 'موظف (staff)',
                                        default => $code,
                                    },
                                ])
                                ->all()),
                        Textarea::make('reason')
                            ->label('سبب تعديل العضوية')
                            ->required()
                            ->rows(3)
                            ->maxLength(500),
                    ])
                    ->requiresConfirmation()
                    ->modalHeading('تعديل حالة وأدوار العضوية')
                    ->action(function (BusinessMembership $record, array $data, Action $action): void {
                        $actor = Filament::auth()->user();
                        abort_unless($actor instanceof User && Gate::forUser($actor)->allows('manage_business_memberships'), 403);

                        /** @var Business $business */
                        $business = $this->getOwnerRecord();

                        $context = new PlatformActionContext(
                            actor: $actor,
                            ability: 'manage_business_memberships',
                            businessId: (string) $business->id,
                            reason: trim((string) ($data['reason'] ?? '')),
                            source: 'filament_admin',
                        );

                        try {
                            /** @var list<string> $roleCodes */
                            $roleCodes = array_values(array_map('strval', (array) ($data['role_codes'] ?? [])));

                            app(AdminBusinessManagementService::class)->updateMembership(
                                $context,
                                $business,
                                $record,
                                (string) $data['status'],
                                $roleCodes,
                            );

                            Notification::make()
                                ->success()
                                ->title('تم تحديث العضوية بنجاح')
                                ->send();
                        } catch (ValidationException $exception) {
                            $messages = $exception->errors();
                            $first = reset($messages);

                            Notification::make()
                                ->danger()
                                ->title('تعذر تحديث العضوية')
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

    private function canManageMemberships(): bool
    {
        $user = Filament::auth()->user();

        return $user instanceof User
            && Gate::forUser($user)->allows('manage_business_memberships');
    }
}
