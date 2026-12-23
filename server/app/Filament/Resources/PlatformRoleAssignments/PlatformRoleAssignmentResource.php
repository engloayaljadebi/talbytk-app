<?php

declare(strict_types=1);

namespace App\Filament\Resources\PlatformRoleAssignments;

use App\Filament\Resources\PlatformRoleAssignments\Pages\ManagePlatformRoleAssignments;
use App\Models\PlatformRoleAssignment;
use App\Models\User;
use App\Services\Platform\PlatformRoleManagementService;
use Filament\Actions\Action;
use Filament\Facades\Filament;
use Filament\Forms\Components\Textarea;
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

final class PlatformRoleAssignmentResource extends Resource
{
    protected static ?string $model = PlatformRoleAssignment::class;

    protected static string|\UnitEnum|null $navigationGroup = 'الأمان والصلاحيات';

    protected static string|\BackedEnum|null $navigationIcon = Heroicon::OutlinedUserGroup;

    protected static ?int $navigationSort = 2;

    protected static ?string $navigationLabel = 'إسناد أدوار المنصة';

    protected static ?string $modelLabel = 'إسناد دور';

    protected static ?string $pluralModelLabel = 'إسنادات أدوار المنصة';

    public static function canViewAny(): bool
    {
        $user = Filament::auth()->user();

        return $user instanceof User
            && Gate::forUser($user)->allows('manage_platform_admins');
    }

    public static function canView(Model $record): bool
    {
        return $record instanceof PlatformRoleAssignment && self::canViewAny();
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
            ->with(['user', 'role', 'grantedBy', 'revokedBy']);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('granted_at', 'desc')
            ->columns([
                TextColumn::make('user.display_name')
                    ->label('المستخدم')
                    ->searchable(),

                TextColumn::make('user.username')
                    ->label('اسم المستخدم')
                    ->searchable(),

                TextColumn::make('user.status')
                    ->label('حالة الحساب')
                    ->badge()
                    ->formatStateUsing(fn (?string $state): string => match ($state) {
                        'active' => 'نشط',
                        'suspended' => 'موقوف',
                        'disabled' => 'معطّل',
                        default => $state ?? '—',
                    }),

                TextColumn::make('role.name_ar')
                    ->label('الدور')
                    ->badge(),

                TextColumn::make('granted_at')
                    ->label('تاريخ المنح')
                    ->dateTime()
                    ->sortable(),

                TextColumn::make('grantedBy.display_name')
                    ->label('مُنح بواسطة')
                    ->placeholder('النظام'),

                TextColumn::make('revoked_at')
                    ->label('الحالة / تاريخ السحب')
                    ->badge()
                    ->placeholder('نشط')
                    ->color(fn ($state): string => $state === null ? 'success' : 'danger'),

                TextColumn::make('revokedBy.display_name')
                    ->label('سُحب بواسطة')
                    ->placeholder('—')
                    ->toggleable(isToggledHiddenByDefault: true),
            ])
            ->filters([
                TernaryFilter::make('active')
                    ->label('حالة الإسناد')
                    ->trueLabel('النشطة فقط')
                    ->falseLabel('المسحوبة فقط')
                    ->queries(
                        true: fn (Builder $query): Builder => $query->whereNull('revoked_at'),
                        false: fn (Builder $query): Builder => $query->whereNotNull('revoked_at'),
                    ),

                SelectFilter::make('role_code')
                    ->label('الدور')
                    ->relationship('role', 'name_ar'),
            ])
            ->recordActions([
                Action::make('revokeRole')
                    ->label('سحب الدور')
                    ->color('danger')
                    ->requiresConfirmation()
                    ->authorize(fn (): bool => self::canViewAny())
                    ->visible(fn (PlatformRoleAssignment $record): bool => $record->revoked_at === null)
                    ->schema([
                        Textarea::make('reason')
                            ->label('سبب سحب الدور')
                            ->required()
                            ->maxLength(1000),
                    ])
                    ->action(function (PlatformRoleAssignment $record, array $data): void {
                        $actor = Filament::auth()->user();
                        abort_unless($actor instanceof User, 403);
                        Gate::forUser($actor)->authorize('manage_platform_admins');

                        try {
                            app(PlatformRoleManagementService::class)->revokeRole(
                                $actor,
                                $record,
                                (string) ($data['reason'] ?? ''),
                            );
                        } catch (AuthorizationException $exception) {
                            Notification::make()->title('غير مصرح')->body($exception->getMessage())->danger()->send();

                            return;
                        }

                        Notification::make()->title('تم سحب الدور وحفظه في السجل')->success()->send();
                    }),
            ])
            ->toolbarActions([]);
    }

    public static function getPages(): array
    {
        return [
            'index' => ManagePlatformRoleAssignments::route('/'),
        ];
    }
}
