<?php

declare(strict_types=1);

namespace App\Filament\Resources\PlatformRoleAssignments\Pages;

use App\Filament\Resources\PlatformRoleAssignments\PlatformRoleAssignmentResource;
use App\Models\PlatformRole;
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

final class ManagePlatformRoleAssignments extends ManageRecords
{
    protected static string $resource = PlatformRoleAssignmentResource::class;

    protected function getHeaderActions(): array
    {
        return [
            Action::make('assignRole')
                ->label('إسناد دور لمستخدم')
                ->color('primary')
                ->authorize(fn (): bool => PlatformRoleAssignmentResource::canViewAny())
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

                    Select::make('role_code')
                        ->label('دور المنصة')
                        ->options(fn (): array => PlatformRole::query()
                            ->where('is_active', true)
                            ->orderBy('name_ar')
                            ->pluck('name_ar', 'code')
                            ->all())
                        ->required(),

                    Textarea::make('reason')
                        ->label('سبب الإسناد')
                        ->maxLength(1000),
                ])
                ->action(function (array $data): void {
                    $actor = Filament::auth()->user();
                    abort_unless($actor instanceof User, 403);
                    Gate::forUser($actor)->authorize('manage_platform_admins');

                    $target = User::query()->findOrFail($data['user_id']);

                    try {
                        app(PlatformRoleManagementService::class)->assignRole(
                            $actor,
                            $target,
                            (string) $data['role_code'],
                            isset($data['reason']) ? (string) $data['reason'] : null,
                        );
                    } catch (AuthorizationException $exception) {
                        Notification::make()->title('غير مصرح')->body($exception->getMessage())->danger()->send();

                        return;
                    }

                    Notification::make()->title('تم إسناد الدور بنجاح')->success()->send();
                }),
        ];
    }
}
