<?php

declare(strict_types=1);

namespace App\Filament\Resources\PlatformPermissionGrants;

use App\Filament\Resources\PlatformPermissionGrants\Pages\ManagePlatformPermissionGrants;
use App\Models\PlatformPermissionGrant;
use App\Models\User;
use App\Services\Platform\PlatformRoleManagementService;
use Filament\Actions\Action;
use Filament\Facades\Filament;
use Filament\Forms\Components\Textarea;
use Filament\Notifications\Notification;
use Filament\Resources\Resource;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\IconColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Filters\TernaryFilter;
use Filament\Tables\Table;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\Gate;

final class PlatformPermissionGrantResource extends Resource
{
    protected static ?string $model = PlatformPermissionGrant::class;

    protected static string|\UnitEnum|null $navigationGroup = 'الأمان والصلاحيات';

    protected static string|\BackedEnum|null $navigationIcon = Heroicon::OutlinedKey;

    protected static ?int $navigationSort = 3;

    protected static ?string $navigationLabel = 'المنح المباشرة للصلاحيات';

    protected static ?string $modelLabel = 'منحة صلاحية';

    protected static ?string $pluralModelLabel = 'المنح المباشرة للصلاحيات';

    public static function canViewAny(): bool
    {
        $user = Filament::auth()->user();

        return $user instanceof User
            && Gate::forUser($user)->allows('manage_platform_admins');
    }

    public static function canView(Model $record): bool
    {
        return $record instanceof PlatformPermissionGrant && self::canViewAny();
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
            ->with(['user', 'permission', 'grantedBy', 'revokedBy']);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('granted_at', 'desc')
            ->columns([
                TextColumn::make('user.display_name')
                    ->label('المستخدم')
                    ->searchable(),

                TextColumn::make('permission.name_ar')
                    ->label('الصلاحية')
                    ->searchable(),

                TextColumn::make('permission.group_code')
                    ->label('المجال')
                    ->badge(),

                IconColumn::make('permission.is_sensitive')
                    ->label('حساسة')
                    ->boolean(),

                TextColumn::make('granted_at')
                    ->label('تاريخ المنح')
                    ->dateTime()
                    ->sortable(),

                TextColumn::make('grantedBy.display_name')
                    ->label('مُنحت بواسطة')
                    ->placeholder('النظام'),

                TextColumn::make('revoked_at')
                    ->label('الحالة / تاريخ السحب')
                    ->badge()
                    ->placeholder('نشطة')
                    ->color(fn ($state): string => $state === null ? 'success' : 'danger'),

                TextColumn::make('revokedBy.display_name')
                    ->label('سُحبت بواسطة')
                    ->placeholder('—')
                    ->toggleable(isToggledHiddenByDefault: true),
            ])
            ->filters([
                TernaryFilter::make('active')
                    ->label('حالة المنحة')
                    ->trueLabel('النشطة فقط')
                    ->falseLabel('المسحوبة فقط')
                    ->queries(
                        true: fn (Builder $query): Builder => $query->whereNull('revoked_at'),
                        false: fn (Builder $query): Builder => $query->whereNotNull('revoked_at'),
                    ),

                SelectFilter::make('permission_code')
                    ->label('الصلاحية')
                    ->relationship('permission', 'name_ar'),
            ])
            ->recordActions([
                Action::make('revokePermission')
                    ->label('سحب الصلاحية')
                    ->color('danger')
                    ->requiresConfirmation()
                    ->authorize(fn (): bool => self::canViewAny())
                    ->visible(fn (PlatformPermissionGrant $record): bool => $record->revoked_at === null)
                    ->schema([
                        Textarea::make('reason')
                            ->label('سبب سحب الصلاحية')
                            ->required()
                            ->maxLength(1000),
                    ])
                    ->action(function (PlatformPermissionGrant $record, array $data): void {
                        $actor = Filament::auth()->user();
                        abort_unless($actor instanceof User, 403);
                        Gate::forUser($actor)->authorize('manage_platform_admins');

                        try {
                            app(PlatformRoleManagementService::class)->revokePermission(
                                $actor,
                                $record,
                                (string) ($data['reason'] ?? ''),
                            );
                        } catch (AuthorizationException $exception) {
                            Notification::make()->title('غير مصرح')->body($exception->getMessage())->danger()->send();

                            return;
                        }

                        Notification::make()->title('تم سحب الصلاحية وحفظها في السجل')->success()->send();
                    }),
            ])
            ->toolbarActions([]);
    }

    public static function getPages(): array
    {
        return [
            'index' => ManagePlatformPermissionGrants::route('/'),
        ];
    }
}
