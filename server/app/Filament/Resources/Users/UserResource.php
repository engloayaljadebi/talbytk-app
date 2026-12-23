<?php

declare(strict_types=1);

namespace App\Filament\Resources\Users;

use App\Filament\Resources\Users\Pages\ManageUsers;
use App\Models\User;
use App\Services\Platform\AdminPasswordResetService;
use App\Services\Platform\AdminUserDeletionService;
use App\Services\Platform\AdminUserStatusService;
use App\Services\Platform\AdminUserUpdateService;
use Filament\Actions\Action;
use Filament\Actions\ViewAction;
use Filament\Facades\Filament;
use Filament\Forms\Components\DatePicker;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\TextInput;
use Filament\Infolists\Components\RepeatableEntry;
use Filament\Infolists\Components\TextEntry;
use Filament\Notifications\Notification;
use Filament\Resources\Resource;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Table;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\Gate;
use Illuminate\Validation\ValidationException;

final class UserResource extends Resource
{
    protected static ?string $model = User::class;

    protected static string|\UnitEnum|null $navigationGroup = 'المستخدمون والاعتمادات';

    protected static string|\BackedEnum|null $navigationIcon = Heroicon::OutlinedUsers;

    protected static ?int $navigationSort = 1;

    protected static ?string $navigationLabel = 'إدارة المستخدمين';

    protected static ?string $modelLabel = 'مستخدم';

    protected static ?string $pluralModelLabel = 'المستخدمون';

    public static function canViewAny(): bool
    {
        $admin = Filament::auth()->user();

        if (! $admin instanceof User) {
            return false;
        }

        $gate = Gate::forUser($admin);

        return $gate->allows('view_users') || $gate->allows('manage_users');
    }

    public static function canCreate(): bool
    {
        // Account creation uses the protected header action.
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
            ->with(['profile', 'contacts'])
            ->withCount(['memberships', 'verifications', 'orders']);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('created_at', 'desc')
            ->columns([
                TextColumn::make('username')
                    ->label('اسم المستخدم')
                    ->searchable()
                    ->sortable(),

                TextColumn::make('display_name')
                    ->label('الاسم الظاهر')
                    ->searchable(),

                TextColumn::make('status')
                    ->label('حالة الحساب')
                    ->badge()
                    ->formatStateUsing(
                        fn (string $state): string => match ($state) {
                            'active' => 'نشط',
                            'suspended' => 'موقوف مؤقتًا',
                            'disabled' => 'معطّل',
                            default => $state,
                        }
                    )
                    ->color(
                        fn (string $state): string => match ($state) {
                            'active' => 'success',
                            'suspended' => 'warning',
                            'disabled' => 'danger',
                            default => 'gray',
                        }
                    ),

                TextColumn::make('memberships_count')
                    ->label('العضويات')
                    ->sortable()
                    ->alignCenter(),

                TextColumn::make('orders_count')
                    ->label('الطلبات')
                    ->sortable()
                    ->alignCenter()
                    ->toggleable(isToggledHiddenByDefault: true),

                TextColumn::make('created_at')
                    ->label('تاريخ الإنشاء')
                    ->dateTime()
                    ->sortable(),
            ])
            ->filters([
                SelectFilter::make('status')
                    ->label('حالة الحساب')
                    ->options([
                        'active' => 'نشط',
                        'suspended' => 'موقوف مؤقتًا',
                        'disabled' => 'معطّل',
                    ]),
            ])
            ->recordActions([
                Action::make('editAccount')
                    ->label('تعديل البيانات')
                    ->color('gray')
                    ->authorize(function (): bool {
                        $admin = Filament::auth()->user();

                        return $admin instanceof User
                            && Gate::forUser($admin)->allows('manage_users');
                    })
                    ->modalHeading('تعديل بيانات المستخدم')
                    ->modalSubmitActionLabel('حفظ التعديلات')
                    ->fillForm(
                        fn (User $record): array => [
                            'username' => $record->username,
                            'display_name' => $record->display_name,
                            'nationality_country_code' => $record->profile?->nationality_country_code,
                            'birth_date' => $record->profile?->birth_date?->format('Y-m-d'),
                        ]
                    )
                    ->schema([
                        Section::make('بيانات الحساب')
                            ->schema([
                                TextInput::make('username')
                                    ->label('اسم المستخدم')
                                    ->required()
                                    ->minLength(3)
                                    ->maxLength(50),

                                TextInput::make('display_name')
                                    ->label('الاسم الظاهر')
                                    ->required()
                                    ->minLength(2)
                                    ->maxLength(160),
                            ])
                            ->columns(2),

                        Section::make('البيانات الشخصية')
                            ->schema([
                                TextInput::make('nationality_country_code')
                                    ->label('رمز دولة الجنسية')
                                    ->helperText(
                                        'رمز الدولة من حرفين مثل YE أو SA'
                                    )
                                    ->maxLength(2),

                                DatePicker::make('birth_date')
                                    ->label('تاريخ الميلاد')
                                    ->maxDate(now()),
                            ])
                            ->columns(2),
                    ])
                    ->action(function (
                        User $record,
                        array $data,
                    ): void {
                        $admin = Filament::auth()->user();

                        abort_unless($admin instanceof User, 403);
                        Gate::forUser($admin)->authorize('manage_users');

                        app(AdminUserUpdateService::class)
                            ->update($admin, $record, $data);

                        Notification::make()
                            ->title('تم تحديث بيانات المستخدم')
                            ->success()
                            ->send();
                    }),
                self::statusAction('suspend', 'إيقاف مؤقت', 'warning', ['active']),
                self::statusAction('disable', 'تعطيل', 'danger', ['active', 'suspended']),
                self::statusAction('activate', 'إعادة تفعيل', 'success', ['suspended', 'disabled']),
                Action::make('resetPassword')
                    ->label('إعادة تعيين كلمة المرور')
                    ->icon('heroicon-o-key')
                    ->color('gray')
                    ->requiresConfirmation()
                    ->authorize(function (?User $record): bool {
                        $admin = Filament::auth()->user();

                        return $admin instanceof User
                            && $record instanceof User
                            && app(AdminPasswordResetService::class)->canRotatePasswordFor($admin, $record);
                    })
                    ->visible(function (User $record): bool {
                        $admin = Filament::auth()->user();

                        return $admin instanceof User
                            && app(AdminPasswordResetService::class)->canRotatePasswordFor($admin, $record);
                    })
                    ->schema([
                        TextInput::make('new_password')
                            ->label('كلمة المرور الجديدة')
                            ->password()
                            ->revealable(false)
                            ->required()
                            ->minLength(12)
                            ->maxLength(200),
                        TextInput::make('new_password_confirmation')
                            ->label('تأكيد كلمة المرور الجديدة')
                            ->password()
                            ->revealable(false)
                            ->required()
                            ->same('new_password'),
                        Textarea::make('reason')
                            ->label('سبب إعادة التعيين')
                            ->required()
                            ->maxLength(1000),
                    ])
                    ->action(function (User $record, array $data, Action $action): void {
                        $admin = Filament::auth()->user();
                        abort_unless($admin instanceof User, 403);
                        Gate::forUser($admin)->authorize('manage_users');
                        Gate::forUser($admin)->authorize('suspend_users');

                        try {
                            app(AdminPasswordResetService::class)->rotate(
                                actor: $admin,
                                target: $record,
                                newPassword: (string) ($data['new_password'] ?? ''),
                                reason: (string) ($data['reason'] ?? ''),
                            );

                            $data['new_password'] = '';
                            $data['new_password_confirmation'] = '';

                            Notification::make()
                                ->success()
                                ->title('تم تدوير كلمة المرور وإلغاء الرموز بنجاح')
                                ->send();
                        } catch (AuthorizationException $exception) {
                            $data['new_password'] = '';
                            $data['new_password_confirmation'] = '';

                            Notification::make()
                                ->danger()
                                ->title('غير مصرح')
                                ->body($exception->getMessage())
                                ->send();
                            $action->halt();
                        } catch (ValidationException $exception) {
                            $data['new_password'] = '';
                            $data['new_password_confirmation'] = '';

                            $messages = $exception->errors();
                            $first = reset($messages);
                            Notification::make()
                                ->danger()
                                ->title('تعذر إعادة تعيين كلمة المرور')
                                ->body(is_array($first) ? (string) reset($first) : $exception->getMessage())
                                ->send();
                            $action->halt();
                        }
                    }),
                Action::make('deleteUnusedUser')
                    ->label('حذف')
                    ->icon('heroicon-o-trash')
                    ->color('danger')
                    ->requiresConfirmation()
                    ->modalHeading('حذف حساب مستخدم غير مرتبط بعمليات')
                    ->modalDescription('سيتم فحص الحساب تلقائياً؛ إذا كان مرتبطاً بأي عضويات أو طلبات أو اعتمادات أو سجلات تدقيق فسيُمنع الحذف.')
                    ->authorize(function (?User $record): bool {
                        $admin = Filament::auth()->user();

                        return $admin instanceof User
                            && $record instanceof User
                            && (string) $admin->id !== (string) $record->id
                            && Gate::forUser($admin)->allows('manage_users')
                            && Gate::forUser($admin)->allows('suspend_users');
                    })
                    ->visible(function (User $record): bool {
                        $admin = Filament::auth()->user();

                        return $admin instanceof User
                            && (string) $admin->id !== (string) $record->id
                            && Gate::forUser($admin)->allows('manage_users')
                            && Gate::forUser($admin)->allows('suspend_users');
                    })
                    ->schema([
                        Textarea::make('reason')
                            ->label('سبب الحذف')
                            ->required()
                            ->maxLength(1000),
                    ])
                    ->action(function (User $record, array $data, Action $action): void {
                        $admin = Filament::auth()->user();
                        abort_unless($admin instanceof User, 403);
                        Gate::forUser($admin)->authorize('manage_users');
                        Gate::forUser($admin)->authorize('suspend_users');

                        try {
                            app(AdminUserDeletionService::class)->deleteUnused(
                                actor: $admin,
                                target: $record,
                                reason: (string) ($data['reason'] ?? ''),
                            );

                            Notification::make()
                                ->success()
                                ->title('تم حذف الحساب غير المرتبط بعمليات بنجاح')
                                ->send();
                        } catch (AuthorizationException $exception) {
                            Notification::make()->danger()->title('غير مصرح')->body($exception->getMessage())->send();
                            $action->halt();
                        } catch (ValidationException $exception) {
                            $messages = $exception->errors();
                            $first = reset($messages);
                            Notification::make()
                                ->danger()
                                ->title('تعذر حذف المستخدم')
                                ->body(is_array($first) ? (string) reset($first) : $exception->getMessage())
                                ->send();
                            $action->halt();
                        }
                    }),
                ViewAction::make()
                    ->label('التفاصيل')
                    ->authorize(
                        fn (User $record): bool => self::canViewAny()
                    ),
            ])
            ->toolbarActions([]);
    }

    public static function canView(
        Model $record
    ): bool {
        return $record instanceof User && self::canViewAny();
    }

    public static function infolist(Schema $schema): Schema
    {
        return $schema->components([
            Section::make('بيانات الحساب')
                ->schema([
                    TextEntry::make('username')
                        ->label('اسم المستخدم'),

                    TextEntry::make('display_name')
                        ->label('الاسم الظاهر'),

                    TextEntry::make('status')
                        ->label('حالة الحساب')
                        ->formatStateUsing(
                            fn (?string $state): string => match ($state) {
                                'active' => 'نشط',
                                'suspended' => 'موقوف مؤقتًا',
                                'disabled' => 'معطّل',
                                default => $state ?? 'غير محدد',
                            }
                        ),

                    TextEntry::make('created_at')
                        ->label('تاريخ إنشاء الحساب')
                        ->dateTime(),
                ])
                ->columns(2),

            Section::make('وسائل الاتصال')
                ->schema([
                    RepeatableEntry::make('contacts')
                        ->label('وسائل الاتصال المسجلة')
                        ->schema([
                            TextEntry::make('type')
                                ->label('نوع الاتصال')
                                ->formatStateUsing(
                                    fn (?string $state): string => match ($state) {
                                        'phone' => 'هاتف',
                                        'email' => 'بريد إلكتروني',
                                        default => $state ?? 'غير محدد',
                                    }
                                ),

                            TextEntry::make('value')
                                ->label('وسيلة الاتصال'),

                            TextEntry::make('is_primary')
                                ->label('الاتصال الرئيسي')
                                ->formatStateUsing(
                                    fn (?bool $state): string => $state ? 'نعم' : 'لا'
                                ),

                            TextEntry::make('verified_at')
                                ->label('تاريخ التوثيق')
                                ->dateTime()
                                ->placeholder('غير موثق'),
                        ])
                        ->columns(2),
                ]),

            Section::make('الملف الشخصي')
                ->schema([
                    TextEntry::make('profile.nationality_country_code')
                        ->label('رمز دولة الجنسية')
                        ->placeholder('غير مسجل'),

                    TextEntry::make('profile.birth_date')
                        ->label('تاريخ الميلاد')
                        ->date('Y-m-d')
                        ->placeholder('غير مسجل'),
                ])
                ->columns(2),

            Section::make('العلاقات التجارية')
                ->schema([
                    TextEntry::make('memberships_count')
                        ->label('عدد العضويات')
                        ->state(
                            fn (User $record): int => (int) ($record->memberships_count ?? $record->memberships()->count())
                        ),

                    TextEntry::make('verifications_count')
                        ->label('عدد عمليات التوثيق')
                        ->state(
                            fn (User $record): int => (int) ($record->verifications_count ?? $record->verifications()->count())
                        ),

                    TextEntry::make('orders_count')
                        ->label('عدد الطلبات')
                        ->state(
                            fn (User $record): int => (int) ($record->orders_count ?? $record->orders()->count())
                        ),
                ])
                ->columns(3),
            Section::make('الوثائق والصور الخاصة')
                ->visible(function (): bool {
                    $admin = Filament::auth()->user();

                    return $admin instanceof User
                        && Gate::forUser($admin)->allows('view_private_documents');
                })
                ->description('الوصول محمي ومُسجّل في سجل التدقيق.')
                ->schema([
                    TextEntry::make('private_profile_photo')
                        ->label('الصورة الشخصية')
                        ->state('فتح الصورة الشخصية')
                        ->url(fn (User $record): string => route('admin.private-assets.user', [
                            'user' => $record->id,
                            'asset' => 'profile-photo',
                        ]), shouldOpenInNewTab: true),

                    TextEntry::make('private_identity_front')
                        ->label('الوثيقة (الأمام)')
                        ->state('فتح الوجه الأمامي')
                        ->url(fn (User $record): string => route('admin.private-assets.user', [
                            'user' => $record->id,
                            'asset' => 'identity-front',
                        ]), shouldOpenInNewTab: true),

                    TextEntry::make('private_identity_back')
                        ->label('الوثيقة (الخلف)')
                        ->state('فتح الوجه الخلفي')
                        ->url(fn (User $record): string => route('admin.private-assets.user', [
                            'user' => $record->id,
                            'asset' => 'identity-back',
                        ]), shouldOpenInNewTab: true),
                ])
                ->columns(3),
        ]);
    }

    /**
     * @param  list<string>  $allowedStatuses
     */
    private static function statusAction(
        string $name,
        string $label,
        string $color,
        array $allowedStatuses,
    ): Action {
        return Action::make($name)
            ->label($label)
            ->color($color)
            ->requiresConfirmation()
            ->authorize(function (?User $record): bool {
                $admin = Filament::auth()->user();

                return $admin instanceof User
                    && $record instanceof User
                    && (string) $admin->id !== (string) $record->id
                    && Gate::forUser($admin)->allows('suspend_users');
            })
            ->visible(fn (User $record): bool => in_array($record->status, $allowedStatuses, true))
            ->schema([
                Textarea::make('reason')
                    ->label('السبب')
                    ->required()
                    ->maxLength(1000),
            ])
            ->action(function (User $record, array $data) use ($name): void {
                $admin = Filament::auth()->user();
                abort_unless($admin instanceof User, 403);
                Gate::forUser($admin)->authorize('suspend_users');

                $service = app(AdminUserStatusService::class);
                $reason = (string) ($data['reason'] ?? '');

                try {
                    match ($name) {
                        'suspend' => $service->suspend($admin, $record, $reason),
                        'disable' => $service->disable($admin, $record, $reason),
                        'activate' => $service->activate($admin, $record, $reason),
                        default => abort(400),
                    };
                } catch (AuthorizationException $exception) {
                    Notification::make()->title('غير مصرح')->body($exception->getMessage())->danger()->send();

                    return;
                }

                Notification::make()
                    ->title(match ($name) {
                        'suspend' => 'تم إيقاف الحساب مؤقتًا',
                        'disable' => 'تم تعطيل الحساب',
                        'activate' => 'تمت إعادة تفعيل الحساب',
                        default => 'تم تحديث الحالة',
                    })
                    ->success()
                    ->send();
            });
    }

    public static function getPages(): array
    {
        return [
            'index' => ManageUsers::route('/'),
        ];
    }
}
