<?php

declare(strict_types=1);

namespace App\Filament\Resources\AuditLogs;

use App\Filament\Resources\AuditLogs\Pages\ListAuditLogs;
use App\Filament\Resources\AuditLogs\Pages\ViewAuditLog;
use App\Models\AuditLog;
use App\Models\User;
use Filament\Actions\ViewAction;
use Filament\Facades\Filament;
use Filament\Forms\Components\DatePicker;
use Filament\Infolists\Components\TextEntry;
use Filament\Resources\Resource;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\Filter;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\Gate;

final class AuditLogResource extends Resource
{
    protected static ?string $model = AuditLog::class;

    protected static string|\UnitEnum|null $navigationGroup = 'الأمان والصلاحيات';

    protected static string|\BackedEnum|null $navigationIcon = Heroicon::OutlinedDocumentCheck;

    protected static ?int $navigationSort = 4;

    protected static ?string $navigationLabel = 'سجل التدقيق';

    protected static ?string $modelLabel = 'سجل تدقيق';

    protected static ?string $pluralModelLabel = 'سجل التدقيق';

    public static function canViewAny(): bool
    {
        $user = Filament::auth()->user();

        return $user instanceof User
            && Gate::forUser($user)->allows('view_audit_logs');
    }

    public static function canView(Model $record): bool
    {
        return $record instanceof AuditLog && self::canViewAny();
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
            ->with(['actor', 'business']);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->defaultSort('created_at', 'desc')
            ->columns([
                TextColumn::make('created_at')
                    ->label('الوقت')
                    ->dateTime()
                    ->sortable(),

                TextColumn::make('actor.display_name')
                    ->label('المنفذ')
                    ->placeholder('النظام')
                    ->searchable(),

                TextColumn::make('action')
                    ->label('العملية')
                    ->searchable()
                    ->badge(),

                TextColumn::make('outcome')
                    ->label('النتيجة')
                    ->badge()
                    ->formatStateUsing(fn (string $state): string => match ($state) {
                        'succeeded' => 'ناجحة',
                        'denied' => 'مرفوضة',
                        'failed' => 'فاشلة',
                        default => $state,
                    })
                    ->color(fn (string $state): string => match ($state) {
                        'succeeded' => 'success',
                        'denied' => 'warning',
                        'failed' => 'danger',
                        default => 'gray',
                    }),

                TextColumn::make('target_type')
                    ->label('نوع الهدف')
                    ->formatStateUsing(fn (string $state): string => class_basename($state))
                    ->searchable(),

                TextColumn::make('business.name')
                    ->label('بالنيابة عن نشاط')
                    ->placeholder('—')
                    ->toggleable(),

                TextColumn::make('ip_address')
                    ->label('IP')
                    ->placeholder('—')
                    ->toggleable(isToggledHiddenByDefault: true),
            ])
            ->filters([
                SelectFilter::make('outcome')
                    ->label('النتيجة')
                    ->options([
                        'succeeded' => 'ناجحة',
                        'denied' => 'مرفوضة',
                        'failed' => 'فاشلة',
                    ]),

                SelectFilter::make('actor_type')
                    ->label('نوع المنفذ')
                    ->options([
                        'platform_admin' => 'مسؤول منصة',
                        'user' => 'مستخدم',
                        'system' => 'النظام',
                    ]),

                Filter::make('created_at')
                    ->label('الفترة الزمنية')
                    ->schema([
                        DatePicker::make('from')->label('من تاريخ'),
                        DatePicker::make('until')->label('إلى تاريخ'),
                    ])
                    ->query(function (Builder $query, array $data): Builder {
                        return $query
                            ->when(
                                $data['from'] ?? null,
                                fn (Builder $q, string $date): Builder => $q->whereDate('created_at', '>=', $date),
                            )
                            ->when(
                                $data['until'] ?? null,
                                fn (Builder $q, string $date): Builder => $q->whereDate('created_at', '<=', $date),
                            );
                    }),
            ])
            ->recordActions([
                ViewAction::make()->label('عرض التفاصيل'),
            ])
            ->toolbarActions([]);
    }

    public static function infolist(Schema $schema): Schema
    {
        return $schema->components([
            Section::make('تفاصيل العملية')
                ->schema([
                    TextEntry::make('action')->label('العملية')->badge(),
                    TextEntry::make('outcome')
                        ->label('النتيجة')
                        ->badge()
                        ->formatStateUsing(fn (string $state): string => match ($state) {
                            'succeeded' => 'ناجحة',
                            'denied' => 'مرفوضة',
                            'failed' => 'فاشلة',
                            default => $state,
                        }),
                    TextEntry::make('actor.display_name')->label('المنفذ')->placeholder('النظام'),
                    TextEntry::make('actor_type')->label('نوع المنفذ'),
                    TextEntry::make('target_type')->label('نوع الهدف'),
                    TextEntry::make('target_id')->label('معرّف الهدف')->placeholder('—'),
                    TextEntry::make('business.name')->label('بالنيابة عن نشاط')->placeholder('—'),
                    TextEntry::make('created_at')->label('الوقت')->dateTime(),
                    TextEntry::make('reason')->label('السبب')->placeholder('—')->columnSpanFull(),
                ])
                ->columns(2),

            Section::make('التغييرات والبيانات التقنية')
                ->schema([
                    TextEntry::make('changes')
                        ->label('التغييرات المسجلة (Allowlist)')
                        ->formatStateUsing(fn (mixed $state): string => is_array($state)
                            ? json_encode($state, JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE) ?: '—'
                            : '—')
                        ->columnSpanFull(),
                    TextEntry::make('request_id')->label('Request ID')->placeholder('—'),
                    TextEntry::make('ip_address')->label('عنوان IP')->placeholder('—'),
                    TextEntry::make('user_agent')->label('User Agent')->placeholder('—')->columnSpanFull(),
                ])
                ->columns(2),
        ]);
    }

    public static function getPages(): array
    {
        return [
            'index' => ListAuditLogs::route('/'),
            'view' => ViewAuditLog::route('/{record}'),
        ];
    }
}
