<?php

use App\Http\Controllers\Admin\PrivateDocumentController;
use Illuminate\Support\Facades\Route;

Route::get('/', function () {
    return view('welcome');
});

Route::prefix('admin/private-assets')
    ->middleware(['web', 'auth:web', 'can:viewPrivateDocuments'])
    ->group(function (): void {
        Route::get('/users/{user}/{asset}', [PrivateDocumentController::class, 'userAsset'])
            ->whereUuid('user')
            ->whereIn('asset', ['profile-photo', 'identity-front', 'identity-back'])
            ->name('admin.private-assets.user');

        Route::get('/businesses/{business}/logo', [PrivateDocumentController::class, 'businessLogo'])
            ->whereUuid('business')
            ->name('admin.private-assets.business-logo');
    });
