<?php

use App\Http\Controllers\Api\V1\Attendance\AttendancePinController;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->middleware(['auth:sanctum', 'throttle:120,1', 'active.user'])
    ->group(function (): void {
        Route::put('/businesses/{business}/attendance/memberships/{membership}/pin', [AttendancePinController::class, 'set'])
            ->whereUuid('business')->whereUuid('membership')
            ->middleware('throttle:10,1,attendance-pin-write:')->name('attendance.pin.set');
        Route::delete('/businesses/{business}/attendance/memberships/{membership}/pin', [AttendancePinController::class, 'revoke'])
            ->whereUuid('business')->whereUuid('membership')
            ->middleware('throttle:10,1,attendance-pin-write:')->name('attendance.pin.revoke');
        Route::post('/businesses/{business}/attendance/memberships/{membership}/pin/provision', [AttendancePinController::class, 'provision'])
            ->whereUuid('business')->whereUuid('membership')
            ->middleware('throttle:10,1,attendance-pin-provision:')->name('attendance.pin.provision');
    });
