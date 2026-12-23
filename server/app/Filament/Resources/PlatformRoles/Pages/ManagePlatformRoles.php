<?php

declare(strict_types=1);

namespace App\Filament\Resources\PlatformRoles\Pages;

use App\Filament\Resources\PlatformRoles\PlatformRoleResource;
use App\Models\User;
use App\Services\Platform\PlatformRoleDefinitionService;
use Filament\Actions\Action;
use Filament\Facades\Filament;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\TextInput;
use Filament\Notifications\Notification;
use Filament\Resources\Pages\ManageRecords;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Support\Facades\Gate;

final class ManagePlatformRoles extends ManageRecords
{
    protected static string $resource = PlatformRoleResource::class;

    protected function getHeaderActions(): array
    {
        return [
            Action::make('createRole')
                ->label('إنشاء دور مخصص')
                ->color('primary')
                ->authorize(fn (): bool => PlatformRoleResource::canViewAny())
                ->schema([
                    TextInput::make('code')
                        ->label('رمز الدور البرمجي')
                        ->helperText('أحرف إنجليزية صغيرة وأرقام وشرطة سفلية فقط.')
                        ->required()
                        ->minLength(3)
                        ->maxLength(50),

                    TextInput::make('name_ar')
                        ->label('اسم الدور بالعربية')
                        ->required()
                        ->minLength(2)
                        ->maxLength(120),

                    Textarea::make('description')
                        ->label('الوصف')
                        ->maxLength(1000),
                ])
                ->action(function (array $data): void {
                    $actor = Filament::auth()->user();
                    abort_unless($actor instanceof User, 403);
                    Gate::forUser($actor)->authorize('manage_platform_admins');

                    try {
                        app(PlatformRoleDefinitionService::class)->createRole($actor, $data);
                    } catch (AuthorizationException $exception) {
                        Notification::make()->title('غير مصرح')->body($exception->getMessage())->danger()->send();

                        return;
                    }

                    Notification::make()->title('تم إنشاء الدور المخصص بنجاح')->success()->send();
                }),
        ];
    }
}
