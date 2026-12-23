<?php

declare(strict_types=1);

namespace App\Filament\Resources\Verifications;

use App\Filament\Resources\Verifications\Pages\ManageVerifications;
use App\Models\User;
use App\Models\Verification;
use App\Services\Business\SupplierApprovalReviewService;
use Filament\Actions\Action;
use Filament\Actions\ViewAction;
use Filament\Facades\Filament;
use Filament\Forms\Components\Textarea;
use Filament\Infolists\Components\RepeatableEntry;
use Filament\Infolists\Components\TextEntry;
use Filament\Notifications\Notification;
use Filament\Resources\Resource;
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
use Symfony\Component\HttpKernel\Exception\ConflictHttpException;

final class VerificationResource extends Resource
{
    protected static ?string $model = Verification::class;

    protected static string|\UnitEnum|null $navigationGroup = 'المستخدمون والاعتمادات';

    protected static string|\BackedEnum|null $navigationIcon = Heroicon::OutlinedShieldCheck;

    protected static ?int $navigationSort = 2;

    protected static ?string $navigationLabel = 'طلبات اعتماد الأنشطة التجارية';

    protected static ?string $modelLabel = 'طلب اعتماد نشاط';

    protected static ?string $pluralModelLabel = 'طلبات اعتماد الأنشطة';

    public static function getNavigationBadge(): ?string
    {
        $user = Filament::auth()->user();

        if (! $user instanceof User) {
            return null;
        }

        $types = self::visibleTypesFor($user);

        if ($types === []) {
            return null;
        }

        $count = Verification::query()
            ->whereIn('verification_type_code', $types)
            ->where('status', 'pending')
            ->count();

        return $count > 0 ? (string) $count : null;
    }

    public static function getNavigationBadgeColor(): ?string
    {
        return 'warning';
    }

    public static function canViewAny(): bool
    {
        $user = Filament::auth()->user();

        return $user instanceof User && self::visibleTypesFor($user) !== [];
    }

    public static function canView(Model $record): bool
    {
        $user = Filament::auth()->user();

        return $user instanceof User
            && $record instanceof Verification
            && in_array($record->verification_type_code, self::visibleTypesFor($user), true);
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

    /**
     * @return list<string>
     */
    public static function visibleTypesFor(User $user): array
    {
        $gate = Gate::forUser($user);

        if ($gate->allows('view_verifications')) {
            return ['supplier_approval', 'shop_approval'];
        }

        $types = [];

        if ($gate->allows('review_supplier_approvals') || $gate->allows('revoke_supplier_approvals')) {
            $types[] = 'supplier_approval';
        }

        if ($gate->allows('review_shop_approvals') || $gate->allows('revoke_shop_approvals')) {
            $types[] = 'shop_approval';
        }

        return $types;
    }

    public static function getEloquentQuery(): Builder
    {
        $user = Filament::auth()->user();
        abort_unless($user instanceof User, 403);

        $types = self::visibleTypesFor($user);
        abort_unless($types !== [], 403);

        return parent::getEloquentQuery()
            ->whereIn('verification_type_code', $types)
            ->with([
                'business.contacts',
                'business.locations',
                'business.categories',
                'requestedBy.contacts',
                'reviewedBy',
                'events.actor',
            ]);
    }

    public static function infolist(Schema $schema): Schema
    {
        return $schema->components([
            TextEntry::make('verification_type_code')
                ->label('نوع الاعتماد')
                ->formatStateUsing(fn (string $state): string => self::typeLabel($state)),
            TextEntry::make('business.name')->label('النشاط'),
            TextEntry::make('business.legal_name')->label('الاسم القانوني')->placeholder('—'),
            TextEntry::make('business.categories.name_ar')->label('فئة النشاط')->badge()->placeholder('—'),
            TextEntry::make('business.description')->label('الوصف')->placeholder('—'),
            TextEntry::make('requestedBy.display_name')->label('مقدم الطلب'),
            TextEntry::make('requestedBy.username')->label('اسم المستخدم'),
            TextEntry::make('requestedBy.status')->label('حالة حساب مقدم الطلب')->badge(),
            TextEntry::make('status')
                ->label('الحالة')
                ->badge()
                ->formatStateUsing(fn (string $state): string => self::statusLabel($state)),
            TextEntry::make('requested_at')->label('تاريخ التقديم')->dateTime(),
            RepeatableEntry::make('requestedBy.contacts')
                ->label('وسائل اتصال مقدم الطلب')
                ->schema([
                    TextEntry::make('type')->label('النوع'),
                    TextEntry::make('value')->label('القيمة'),
                ])
                ->columns(2)
                ->columnSpanFull(),
            RepeatableEntry::make('business.contacts')
                ->label('وسائل اتصال النشاط')
                ->schema([
                    TextEntry::make('type')->label('النوع'),
                    TextEntry::make('value')->label('القيمة'),
                    TextEntry::make('label')->label('الوصف')->placeholder('—'),
                ])
                ->columns(3)
                ->columnSpanFull(),
            RepeatableEntry::make('business.locations')
                ->label('مواقع النشاط')
                ->schema([
                    TextEntry::make('name')->label('الموقع'),
                    TextEntry::make('country_code')->label('الدولة'),
                    TextEntry::make('administrative_area')->label('المحافظة')->placeholder('—'),
                    TextEntry::make('locality')->label('المدينة')->placeholder('—'),
                    TextEntry::make('district')->label('الحي')->placeholder('—'),
                    TextEntry::make('street_address')->label('العنوان')->placeholder('—'),
                    TextEntry::make('address_notes')->label('ملاحظات العنوان')->placeholder('—'),
                    TextEntry::make('map_link')
                        ->label('الخريطة')
                        ->state(fn ($record): string => $record->latitude !== null && $record->longitude !== null
                            ? 'فتح على خرائط Google'
                            : 'لا توجد إحداثيات')
                        ->url(fn ($record): ?string => $record->latitude !== null && $record->longitude !== null
                            ? "https://www.google.com/maps?q={$record->latitude},{$record->longitude}"
                            : null, shouldOpenInNewTab: true),
                ])
                ->columns(4)
                ->columnSpanFull(),
            TextEntry::make('private_identity_front')
                ->label('هوية مقدم الطلب (الوجه الأمامي)')
                ->state('فتح الوثيقة')
                ->visible(function (): bool {
                    $user = Filament::auth()->user();

                    return $user instanceof User
                        && Gate::forUser($user)->allows('view_private_documents');
                })
                ->url(fn (Verification $record): ?string => $record->requested_by_user_id !== null
                    ? route('admin.private-assets.user', [
                        'user' => $record->requested_by_user_id,
                        'asset' => 'identity-front',
                    ])
                    : null, shouldOpenInNewTab: true),
            TextEntry::make('private_identity_back')
                ->label('هوية مقدم الطلب (الوجه الخلفي)')
                ->state('فتح الوثيقة')
                ->visible(function (): bool {
                    $user = Filament::auth()->user();

                    return $user instanceof User
                        && Gate::forUser($user)->allows('view_private_documents');
                })
                ->url(fn (Verification $record): ?string => $record->requested_by_user_id !== null
                    ? route('admin.private-assets.user', [
                        'user' => $record->requested_by_user_id,
                        'asset' => 'identity-back',
                    ])
                    : null, shouldOpenInNewTab: true),
            TextEntry::make('reviewedBy.display_name')->label('المراجع'),
            TextEntry::make('reviewed_at')->label('وقت المراجعة')->dateTime(),
            TextEntry::make('revoked_at')->label('وقت الإلغاء')->dateTime()->placeholder('—'),
            TextEntry::make('review_note')->label('ملاحظة القرار'),
            RepeatableEntry::make('events')
                ->label('سجل أحداث الاعتماد (للقراءة فقط)')
                ->schema([
                    TextEntry::make('from_status')
                        ->label('من')
                        ->formatStateUsing(fn (?string $state): string => $state !== null ? self::statusLabel($state) : 'طلب جديد'),
                    TextEntry::make('to_status')
                        ->label('إلى')
                        ->formatStateUsing(fn (string $state): string => self::statusLabel($state)),
                    TextEntry::make('actor.display_name')
                        ->label('المنفذ')
                        ->placeholder('النظام'),
                    TextEntry::make('note')
                        ->label('الملاحظة')
                        ->placeholder('—'),
                    TextEntry::make('created_at')
                        ->label('الوقت')
                        ->dateTime(),
                ])
                ->columns(2)
                ->columnSpanFull(),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('requested_at', 'desc')
            ->columns([
                TextColumn::make('verification_type_code')
                    ->label('نوع الاعتماد')
                    ->formatStateUsing(fn (string $state): string => self::typeLabel($state)),
                TextColumn::make('business.name')
                    ->label('النشاط')
                    ->searchable(),
                TextColumn::make('requestedBy.display_name')
                    ->label('مقدم الطلب')
                    ->searchable(),
                TextColumn::make('status')
                    ->label('الحالة')
                    ->badge()
                    ->formatStateUsing(fn (string $state): string => self::statusLabel($state))
                    ->color(fn (string $state): string => match ($state) {
                        'approved' => 'success',
                        'rejected', 'revoked' => 'danger',
                        'pending', 'requires_info' => 'warning',
                        default => 'gray',
                    }),
                TextColumn::make('requested_at')
                    ->label('تاريخ التقديم')
                    ->dateTime()
                    ->sortable(),
                TextColumn::make('reviewedBy.display_name')->label('المراجع'),
                TextColumn::make('reviewed_at')->label('وقت القرار')->dateTime(),
            ])
            ->filters([
                SelectFilter::make('status')->label('الحالة')->options([
                    'pending' => 'قيد المراجعة',
                    'requires_info' => 'بانتظار استكمال معلومات',
                    'approved' => 'مقبول',
                    'rejected' => 'مرفوض',
                    'revoked' => 'ملغى',
                    'expired' => 'منتهي',
                ]),
                SelectFilter::make('verification_type_code')->label('نوع الاعتماد')->options([
                    'supplier_approval' => 'اعتماد مورد',
                    'shop_approval' => 'اعتماد متجر / عميل',
                ]),
            ])
            ->recordActions([
                ViewAction::make()->label('التفاصيل'),
                self::decisionAction('approve', 'موافقة', 'success', ['pending']),
                self::decisionAction('requestInfo', 'طلب معلومات', 'warning', ['pending']),
                self::decisionAction('reject', 'رفض', 'danger', ['pending', 'requires_info']),
                self::decisionAction('revoke', 'إلغاء الاعتماد', 'danger', ['approved'], isRevoke: true),
            ])
            ->toolbarActions([]);
    }

    /**
     * @param  list<string>  $allowedStatuses
     */
    private static function decisionAction(
        string $name,
        string $label,
        string $color,
        array $allowedStatuses,
        bool $isRevoke = false,
    ): Action {
        $requiresNote = in_array($name, ['reject', 'requestInfo', 'revoke'], true);

        return Action::make($name)
            ->label($label)
            ->color($color)
            ->requiresConfirmation()
            ->authorize(function (?Verification $record) use ($isRevoke): bool {
                $user = Filament::auth()->user();

                if (! $user instanceof User || ! $record instanceof Verification) {
                    return false;
                }

                return Gate::forUser($user)->allows(
                    self::permissionFor($record->verification_type_code, $isRevoke),
                );
            })
            ->visible(fn (Verification $record): bool => in_array($record->status, $allowedStatuses, true))
            ->schema([
                Textarea::make('review_note')
                    ->label(match ($name) {
                        'reject' => 'سبب الرفض',
                        'requestInfo' => 'المعلومات المطلوبة',
                        'revoke' => 'سبب إلغاء الاعتماد',
                        default => 'ملاحظة الموافقة',
                    })
                    ->required($requiresNote)
                    ->maxLength(2000),
            ])
            ->action(function (Verification $record, array $data) use ($name, $isRevoke): void {
                $reviewer = Filament::auth()->user();
                abort_unless($reviewer instanceof User, 403);
                abort_unless(static::canView($record), 403);

                Gate::forUser($reviewer)->authorize(
                    self::permissionFor($record->verification_type_code, $isRevoke),
                );

                $service = app(SupplierApprovalReviewService::class);
                $note = (string) ($data['review_note'] ?? '');

                try {
                    match ($name) {
                        'approve' => $service->approve($record->id, $reviewer, $note),
                        'requestInfo' => $service->requestInfo($record->id, $reviewer, $note),
                        'reject' => $service->reject($record->id, $reviewer, $note),
                        'revoke' => $service->revoke($record->id, $reviewer, $note),
                        default => abort(400),
                    };
                } catch (AuthorizationException) {
                    abort(403);
                } catch (ConflictHttpException) {
                    throw ValidationException::withMessages([
                        'review_note' => 'تعذر تنفيذ القرار لأن حالة الطلب أو النشاط تغيرت. أغلق النافذة وحدّث القائمة.',
                    ]);
                }

                $target = $record->verification_type_code === 'shop_approval'
                    ? 'المتجر'
                    : 'المورد';

                Notification::make()
                    ->title(match ($name) {
                        'approve' => 'تم اعتماد '.$target,
                        'requestInfo' => 'تم طلب استكمال معلومات '.$target,
                        'reject' => 'تم رفض طلب '.$target,
                        'revoke' => 'تم إلغاء اعتماد '.$target,
                        default => 'تم تحديث الطلب',
                    })
                    ->success()
                    ->send();
            });
    }

    private static function permissionFor(string $verificationTypeCode, bool $isRevoke): string
    {
        return match ($verificationTypeCode) {
            'supplier_approval' => $isRevoke ? 'revoke_supplier_approvals' : 'review_supplier_approvals',
            'shop_approval' => $isRevoke ? 'revoke_shop_approvals' : 'review_shop_approvals',
            default => 'manage_platform_admins',
        };
    }

    private static function typeLabel(string $state): string
    {
        return match ($state) {
            'shop_approval' => 'اعتماد متجر / عميل',
            'supplier_approval' => 'اعتماد مورد',
            default => $state,
        };
    }

    private static function statusLabel(string $state): string
    {
        return match ($state) {
            'pending' => 'قيد المراجعة',
            'requires_info' => 'بانتظار استكمال معلومات',
            'approved' => 'مقبول',
            'rejected' => 'مرفوض',
            'revoked' => 'ملغى',
            'expired' => 'منتهي',
            default => $state,
        };
    }

    public static function getPages(): array
    {
        return [
            'index' => ManageVerifications::route('/'),
        ];
    }
}
