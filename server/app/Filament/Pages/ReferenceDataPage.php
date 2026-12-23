<?php

declare(strict_types=1);

namespace App\Filament\Pages;

use App\Models\BusinessCapability;
use App\Models\BusinessRole;
use App\Models\User;
use App\Models\VerificationType;
use Filament\Facades\Filament;
use Filament\Pages\Page;
use Filament\Support\Icons\Heroicon;
use Illuminate\Support\Facades\Gate;

final class ReferenceDataPage extends Page
{
    protected static string|\UnitEnum|null $navigationGroup = 'إدارة القطاعات والكتالوج';

    protected static string|\BackedEnum|null $navigationIcon = Heroicon::OutlinedBookOpen;

    protected static ?int $navigationSort = 10;

    protected static ?string $navigationLabel = 'البيانات المرجعية';

    protected static ?string $title = 'البيانات المرجعية للنظام (للقراءة فقط)';

    protected string $view = 'filament.pages.reference-data';

    public static function canAccess(): bool
    {
        $user = Filament::auth()->user();

        return $user instanceof User
            && Gate::forUser($user)->allows('view_businesses');
    }

    /** @return array<string, mixed> */
    protected function getViewData(): array
    {
        return [
            'capabilities' => BusinessCapability::query()->orderBy('code')->get(['code', 'retired_at']),
            'roles' => BusinessRole::query()->orderBy('code')->get(['code', 'is_active']),
            'verificationTypes' => VerificationType::query()->orderBy('code')->get(['code', 'subject_kind', 'retired_at']),
        ];
    }
}
