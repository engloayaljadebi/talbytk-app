<?php

use App\Http\Controllers\Api\V1\Attendance\AttendanceEventController;
use Illuminate\Support\Facades\Route;

Route::prefix('v1/businesses/{business}/attendance')
    ->middleware(['auth:sanctum', 'throttle:120,1', 'active.user'])
    ->group(function (): void {
        Route::post('/events', [AttendanceEventController::class, 'sync'])->whereUuid('business')->middleware('throttle:60,1,attendance-event-sync:')->name('attendance.events.sync');
        Route::post('/records/{record}/review', [AttendanceEventController::class, 'review'])->whereUuid('business')->whereUuid('record')->middleware('throttle:30,1,attendance-event-review:')->name('attendance.events.review');
    });
