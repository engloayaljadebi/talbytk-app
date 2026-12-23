<?php

declare(strict_types=1);

namespace App\Filament\Resources\Businesses\Pages;

use App\Filament\Resources\Businesses\BusinessResource;
use Filament\Resources\Pages\ListRecords;

final class ListBusinesses extends ListRecords
{
    protected static string $resource = BusinessResource::class;
}
