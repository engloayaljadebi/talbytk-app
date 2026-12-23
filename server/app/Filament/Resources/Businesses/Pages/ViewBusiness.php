<?php

declare(strict_types=1);

namespace App\Filament\Resources\Businesses\Pages;

use App\Filament\Resources\Businesses\BusinessResource;
use App\Models\Business;
use App\Models\User;
use App\Services\Platform\AdminBusinessManagementService;
use App\Support\Platform\PlatformActionContext;
use Filament\Actions\Action;
use Filament\Facades\Filament;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\TextInput;
use Filament\Notifications\Notification;
use Filament\Resources\Pages\ViewRecord;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Support\Facades\Gate;
use Illuminate\Validation\ValidationException;

final class ViewBusiness extends ViewRecord
{
    protected static string $resource = BusinessResource::class;

    protected function getHeaderActions(): array
    {
        return [
            Action::make('editBusiness')
                ->label('تعديل بيانات النشاط')
                ->icon('heroicon-o-pencil-square')
                ->color('primary')
                ->visible(fn (): bool => $this->canManageBusinesses())
                ->authorize(fn (): bool => $this->canManageBusinesses())
                ->fillForm(function (): array {
                    /** @var Business $record */
                    $record = $this->getRecord();

                    return [
                        'name' => $record->name,
                        'legal_name' => $record->legal_name,
                        'description' => $record->description,
                    ];
                })
                ->schema([
                    TextInput::make('name')
                        ->label('الاسم التجاري')
                        ->required()
                        ->minLength(2)
                        ->maxLength(200),
                    TextInput::make('legal_name')
                        ->label('الاسم القانوني')
                        ->maxLength(250),
                    Textarea::make('description')
                        ->label('الوصف')
                        ->rows(3)
                        ->maxLength(5000),
                    Textarea::make('reason')
                        ->label('سبب التعديل (اختياري)')
                        ->rows(2)
                        ->maxLength(500),
                ])
                ->action(function (array $data, Action $action): void {
                    $actor = $this->requirePermission('manage_businesses');
                    /** @var Business $business */
                    $business = $this->getRecord();

                    $context = new PlatformActionContext(
                        actor: $actor,
                        ability: 'manage_businesses',
                        businessId: (string) $business->id,
                        reason: isset($data['reason']) && trim((string) $data['reason']) !== ''
                            ? trim((string) $data['reason'])
                            : null,
                        source: 'filament_admin',
                    );

                    try {
                        app(AdminBusinessManagementService::class)->updateBusiness($context, $business, [
                            'name' => $data['name'],
                            'legal_name' => $data['legal_name'] ?? null,
                            'description' => $data['description'] ?? null,
                        ]);

                        $this->refreshFormData(['name', 'legal_name', 'description']);

                        Notification::make()
                            ->success()
                            ->title('تم تحديث بيانات النشاط التجاري بنجاح')
                            ->send();
                    } catch (ValidationException $exception) {
                        $this->notifyError('تعذر تحديث بيانات النشاط', $this->firstErrorMessage($exception));
                        $action->halt();
                    } catch (AuthorizationException $exception) {
                        $this->notifyError('غير مصرح بتنفيذ العملية', $exception->getMessage());
                        $action->halt();
                    }
                }),

            Action::make('changeStatus')
                ->label('تغيير حالة النشاط')
                ->icon('heroicon-o-shield-exclamation')
                ->color('warning')
                ->visible(fn (): bool => $this->canManageBusinesses())
                ->authorize(fn (): bool => $this->canManageBusinesses())
                ->fillForm(function (): array {
                    /** @var Business $record */
                    $record = $this->getRecord();

                    return ['status' => $record->status];
                })
                ->schema([
                    Select::make('status')
                        ->label('الحالة الجديدة')
                        ->required()
                        ->options([
                            'active' => 'نشط',
                            'suspended' => 'موقوف',
                            'closed' => 'مغلق',
                        ]),
                    Textarea::make('reason')
                        ->label('سبب تغيير الحالة')
                        ->required()
                        ->rows(3)
                        ->maxLength(500),
                ])
                ->requiresConfirmation()
                ->modalHeading('تغيير حالة النشاط التجاري')
                ->action(function (array $data, Action $action): void {
                    $actor = $this->requirePermission('manage_businesses');
                    /** @var Business $business */
                    $business = $this->getRecord();

                    $context = new PlatformActionContext(
                        actor: $actor,
                        ability: 'manage_businesses',
                        businessId: (string) $business->id,
                        reason: trim((string) ($data['reason'] ?? '')),
                        source: 'filament_admin',
                    );

                    try {
                        app(AdminBusinessManagementService::class)->setBusinessStatus(
                            $context,
                            $business,
                            (string) $data['status'],
                        );

                        $this->refreshFormData(['status']);

                        Notification::make()
                            ->success()
                            ->title('تم تحديث حالة النشاط التجاري بنجاح')
                            ->send();
                    } catch (ValidationException $exception) {
                        $this->notifyError('تعذر تغيير حالة النشاط', $this->firstErrorMessage($exception));
                        $action->halt();
                    } catch (AuthorizationException $exception) {
                        $this->notifyError('غير مصرح بتنفيذ العملية', $exception->getMessage());
                        $action->halt();
                    }
                }),
        ];
    }

    private function canManageBusinesses(): bool
    {
        $user = Filament::auth()->user();

        return $user instanceof User
            && Gate::forUser($user)->allows('manage_businesses');
    }

    private function requirePermission(string $permission): User
    {
        $actor = Filament::auth()->user();
        abort_unless($actor instanceof User && Gate::forUser($actor)->allows($permission), 403);

        return $actor;
    }

    private function notifyError(string $title, string $body): void
    {
        Notification::make()
            ->danger()
            ->title($title)
            ->body($body)
            ->send();
    }

    private function firstErrorMessage(ValidationException $exception): string
    {
        $messages = $exception->errors();
        $first = reset($messages);

        return is_array($first) ? (string) reset($first) : $exception->getMessage();
    }
}
