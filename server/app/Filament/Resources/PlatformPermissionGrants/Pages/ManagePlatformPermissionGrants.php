<?php

declare(strict_types=1);

namespace App\Filament\Resources\PlatformPermissionGrants\Pages;

use App\Filament\Resources\PlatformPermissionGrants\PlatformPermissionGrantResource;
use App\Models\PlatformPermission;
use App\Models\User;
use App\Services\Platform\PlatformRoleManagementService;
use Filament\Actions\Action;
use Filament\Facades\Filament;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\Textarea;
use Filament\Notifications\Notification;
use Filament\Resources\Pages\ManageRecords;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Support\Facades\Gate;

final class ManagePlatformPermissionGrants extends ManageRecords
{
    protected static string $resource = PlatformPermissionGrantResource::class;

    protected function getHeaderActions(): array
    {
        return [
            Action::make('grantPermission')
                ->label('منح صلاحية مباشرة')
                ->color('primary')
                ->authorize(fn (): bool => PlatformPermissionGrantResource::canViewAny())
                ->schema([
                    Select::make('user_id')
                        ->label('المستخدم')
                        ->searchable()
                        ->getSearchResultsUsing(fn (string $search): array => User::query()
                            ->where('status', 'active')
                            ->where(fn ($query) => $query
                                ->where('username', 'ilike', "%{$search}%")
                                ->orWhere('display_name', 'ilike', "%{$search}%"))
                            ->orderBy('display_name')
                            ->limit(25)
                            ->get()
                            ->mapWithKeys(fn (User $u): array => [
                                $u->id => "{$u->display_name} ({$u->username})",
                            ])
                            ->all())
                        ->getOptionLabelUsing(function (?string $value): ?string {
                            $user = $value ? User::query()->find($value) : null;

                            return $user ? "{$user->display_name} ({$user->username})" : null;
                        })
                        ->required(),

                    Select::make('permission_code')
                        ->label('الصلاحية')
                        ->searchable()
                        ->options(fn (): array => PlatformPermission::query()
                            ->orderBy('group_code')
                            ->orderBy('code')
                            ->get()
                            ->mapWithKeys(fn (PlatformPermission $p): array => [
                                $p->code => $p->name_ar.($p->is_sensitive ? ' (حساسة)' : '')." — {$p->group_code}",
                            ])
                            ->all())
                        ->required(),

                    Textarea::make('reason')
                        ->label('سبب المنح')
                        ->maxLength(1000),
                ])
                ->action(function (array $data): void {
                    $actor = Filament::auth()->user();
                    abort_unless($actor instanceof User, 403);
                    Gate::forUser($actor)->authorize('manage_platform_admins');

                    $target = User::query()->findOrFail($data['user_id']);

                    try {
                        app(PlatformRoleManagementService::class)->grantPermission(
                            $actor,
                            $target,
                            (string) $data['permission_code'],
                            isset($data['reason']) ? (string) $data['reason'] : null,
                        );
                    } catch (AuthorizationException $exception) {
                        Notification::make()->title('غير مصرح')->body($exception->getMessage())->danger()->send();

                        return;
                    }

                    Notification::make()->title('تم منح الصلاحية المباشرة بنجاح')->success()->send();
                }),
        ];
    }
}
