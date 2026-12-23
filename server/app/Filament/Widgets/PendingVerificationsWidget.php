<?php

declare(strict_types=1);

namespace App\Filament\Widgets;

use App\Filament\Resources\Verifications\VerificationResource;
use App\Models\User;
use App\Models\Verification;
use Filament\Facades\Filament;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use Filament\Widgets\TableWidget;
use Illuminate\Support\Facades\Gate;

final class PendingVerificationsWidget extends TableWidget
{
    protected static ?int $sort = 2;

    protected static ?string $heading = 'أحدث طلبات الاعتماد المعلقة';

    protected int|string|array $columnSpan = 'full';

    public static function canView(): bool
    {
        $user = Filament::auth()->user();

        return $user instanceof User
            && Gate::forUser($user)->allows('viewVerifications');
    }

    public function table(Table $table): Table
    {
        return $table
            ->query(
                Verification::query()
                    ->whereIn('verification_type_code', ['supplier_approval', 'shop_approval'])
                    ->where('status', 'pending')
                    ->with(['business', 'requestedBy'])
                    ->latest('requested_at')
                    ->limit(5),
            )
            ->columns([
                TextColumn::make('verification_type_code')
                    ->label('النوع')
                    ->formatStateUsing(fn (string $state): string => match ($state) {
                        'supplier_approval' => 'اعتماد مورد',
                        'shop_approval' => 'اعتماد متجر',
                        default => $state,
                    }),
                TextColumn::make('business.name')->label('النشاط'),
                TextColumn::make('requestedBy.display_name')->label('مقدم الطلب'),
                TextColumn::make('requested_at')->label('تاريخ الطلب')->dateTime(),
            ])
            ->recordUrl(fn (): string => VerificationResource::getUrl('index'))
            ->paginated(false);
    }
}
