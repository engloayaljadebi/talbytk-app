<?php

declare(strict_types=1);

namespace App\Filament\Resources\PlatformRoles;

use App\Filament\Resources\PlatformRoles\Pages\ManagePlatformRoles;
use App\Models\PlatformPermission;
use App\Models\PlatformRole;
use App\Models\User;
use App\Services\Platform\PlatformRoleDefinitionService;
use Filament\Actions\Action;
use Filament\Actions\ViewAction;
use Filament\Facades\Filament;
use Filament\Forms\Components\CheckboxList;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\TextInput;
use Filament\Infolists\Components\IconEntry;
use Filament\Infolists\Components\RepeatableEntry;
use Filament\Infolists\Components\TextEntry;
use Filament\Notifications\Notification;
use Filament\Resources\Resource;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\IconColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\TernaryFilter;
use Filament\Tables\Table;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\Gate;
use Illuminate\Validation\ValidationException;

final class PlatformRoleResource extends Resource
{
    protected static ?string $model = PlatformRole::class;

    protected static string|\UnitEnum|null $navigationGroup = 'الأمان والصلاحيات';

    protected static string|\BackedEnum|null $navigationIcon = Heroicon::OutlinedLockClosed;

    protected static ?int $navigationSort = 1;

    protected static ?string $navigationLabel = 'أدوار المنصة';

    protected static ?string $modelLabel = 'دور منصة';

    protected static ?string $pluralModelLabel = 'أدوار المنصة';

    public static function canViewAny(): bool
    {
        $user = Filament::auth()->user();

        return $user instanceof User
            && Gate::forUser($user)->allows('manage_platform_admins');
    }

    public static function canView(Model $record): bool
    {
        return $record instanceof PlatformRole && self::canViewAny();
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
            ->with(['permissions'])
            ->withCount(['permissions', 'assignments']);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('is_system', 'desc')
            ->columns([
                TextColumn::make('name_ar')
                    ->label('اسم الدور')
                    ->searchable()
                    ->sortable(),

                TextColumn::make('code')
                    ->label('الرمز')
                    ->searchable()
                    ->badge(),

                IconColumn::make('is_system')
                    ->label('نظامي')
                    ->boolean()
                    ->sortable(),

                IconColumn::make('is_active')
                    ->label('نشط')
                    ->boolean()
                    ->sortable(),

                TextColumn::make('permissions_count')
                    ->label('الصلاحيات')
                    ->alignCenter()
                    ->sortable(),

                TextColumn::make('assignments_count')
                    ->label('سجلات الإسناد')
                    ->alignCenter()
                    ->sortable(),

                TextColumn::make('updated_at')
                    ->label('آخر تحديث')
                    ->dateTime()
                    ->sortable(),
            ])
            ->filters([
                TernaryFilter::make('is_active')
                    ->label('الحالة')
                    ->trueLabel('نشط فقط')
                    ->falseLabel('معطّل فقط'),

                TernaryFilter::make('is_system')
                    ->label('النوع')
                    ->trueLabel('نظامي فقط')
                    ->falseLabel('مخصص فقط'),
            ])
            ->recordActions([
                ViewAction::make()->label('عرض'),

                Action::make('editRole')
                    ->label('تعديل')
                    ->color('gray')
                    ->authorize(fn (): bool => self::canViewAny())
                    ->fillForm(fn (PlatformRole $record): array => [
                        'name_ar' => $record->name_ar,
                        'description' => $record->description,
                    ])
                    ->schema([
                        TextInput::make('name_ar')
                            ->label('اسم الدور بالعربية')
                            ->required()
                            ->minLength(2)
                            ->maxLength(120),

                        Textarea::make('description')
                            ->label('الوصف')
                            ->maxLength(1000),
                    ])
                    ->action(function (PlatformRole $record, array $data): void {
                        $actor = Filament::auth()->user();
                        abort_unless($actor instanceof User, 403);
                        Gate::forUser($actor)->authorize('manage_platform_admins');

                        try {
                            app(PlatformRoleDefinitionService::class)->updateRole($actor, $record, $data);
                        } catch (AuthorizationException $exception) {
                            Notification::make()->title('غير مصرح')->body($exception->getMessage())->danger()->send();

                            return;
                        } catch (ValidationException $exception) {
                            throw $exception;
                        }

                        Notification::make()->title('تم تحديث بيانات الدور')->success()->send();
                    }),

                Action::make('toggleActive')
                    ->label(fn (PlatformRole $record): string => $record->is_active ? 'تعطيل' : 'تفعيل')
                    ->color(fn (PlatformRole $record): string => $record->is_active ? 'warning' : 'success')
                    ->requiresConfirmation()
                    ->authorize(fn (): bool => self::canViewAny())
                    ->visible(fn (PlatformRole $record): bool => $record->code !== 'platform_super_admin')
                    ->schema([
                        Textarea::make('reason')
                            ->label('السبب')
                            ->required()
                            ->maxLength(1000),
                    ])
                    ->action(function (PlatformRole $record, array $data): void {
                        $actor = Filament::auth()->user();
                        abort_unless($actor instanceof User, 403);
                        Gate::forUser($actor)->authorize('manage_platform_admins');

                        $targetActive = ! (bool) $record->is_active;

                        try {
                            app(PlatformRoleDefinitionService::class)->setRoleActive(
                                $actor,
                                $record,
                                $targetActive,
                                (string) ($data['reason'] ?? ''),
                            );
                        } catch (AuthorizationException $exception) {
                            Notification::make()->title('غير مصرح')->body($exception->getMessage())->danger()->send();

                            return;
                        }

                        Notification::make()
                            ->title($targetActive ? 'تم تفعيل الدور' : 'تم تعطيل الدور')
                            ->success()
                            ->send();
                    }),

                Action::make('managePermissions')
                    ->label('الصلاحيات')
                    ->color('primary')
                    ->authorize(fn (): bool => self::canViewAny())
                    ->fillForm(fn (PlatformRole $record): array => [
                        'permissions' => $record->permissions->pluck('code')->all(),
                    ])
                    ->schema([
                        CheckboxList::make('permissions')
                            ->label('الصلاحيات المرتبطة بالدور')
                            ->options(fn (): array => PlatformPermission::query()
                                ->orderBy('group_code')
                                ->orderBy('code')
                                ->get()
                                ->mapWithKeys(fn (PlatformPermission $p): array => [
                                    $p->code => $p->name_ar.($p->is_sensitive ? ' (حساسة)' : '')." — {$p->group_code}",
                                ])
                                ->all())
                            ->columns(2)
                            ->searchable(),

                        Textarea::make('reason')
                            ->label('سبب التعديل')
                            ->required()
                            ->maxLength(1000),
                    ])
                    ->action(function (PlatformRole $record, array $data): void {
                        $actor = Filament::auth()->user();
                        abort_unless($actor instanceof User, 403);
                        Gate::forUser($actor)->authorize('manage_platform_admins');

                        try {
                            app(PlatformRoleDefinitionService::class)->syncRolePermissions(
                                $actor,
                                $record,
                                array_values($data['permissions'] ?? []),
                                (string) ($data['reason'] ?? ''),
                            );
                        } catch (AuthorizationException $exception) {
                            Notification::make()->title('غير مصرح')->body($exception->getMessage())->danger()->send();

                            return;
                        }

                        Notification::make()->title('تم تحديث صلاحيات الدور')->success()->send();
                    }),
            ])
            ->toolbarActions([]);
    }

    public static function infolist(Schema $schema): Schema
    {
        return $schema->components([
            Section::make('بيانات الدور')
                ->schema([
                    TextEntry::make('name_ar')->label('اسم الدور'),
                    TextEntry::make('code')->label('الرمز')->badge(),
                    IconEntry::make('is_system')->label('دور نظامي')->boolean(),
                    IconEntry::make('is_active')->label('نشط')->boolean(),
                    TextEntry::make('description')->label('الوصف')->placeholder('—')->columnSpanFull(),
                ])
                ->columns(2),

            Section::make('الصلاحيات المرتبطة')
                ->schema([
                    RepeatableEntry::make('permissions')
                        ->label('الصلاحيات')
                        ->schema([
                            TextEntry::make('name_ar')->label('الصلاحية'),
                            TextEntry::make('code')->label('الرمز')->badge(),
                            TextEntry::make('group_code')->label('المجال'),
                            IconEntry::make('is_sensitive')->label('حساسة')->boolean(),
                        ])
                        ->columns(4),
                ]),
        ]);
    }

    public static function getPages(): array
    {
        return [
            'index' => ManagePlatformRoles::route('/'),
        ];
    }
}
