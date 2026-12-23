<?php

declare(strict_types=1);

namespace App\Filament\Resources\PlatformSettings\Pages;

use App\Filament\Resources\PlatformSettings\PlatformSettingResource;
use Filament\Resources\Pages\ManageRecords;

final class ManagePlatformSettings extends ManageRecords
{
    protected static string $resource = PlatformSettingResource::class;
}
