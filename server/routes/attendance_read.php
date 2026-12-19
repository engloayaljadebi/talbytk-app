<?php

use App\Http\Controllers\Api\V1\Attendance\AttendanceReadController;
use Illuminate\Support\Facades\Route;

Route::prefix('v1/businesses/{business}/attendance')
    ->middleware(['auth:sanctum', 'throttle:120,1', 'active.user'])
    ->group(function (): void {
        Route::get('/snapshot', [AttendanceReadController::class, 'snapshot'])->whereUuid('business')->middleware('throttle:30,1,attendance-snapshot:')->name('attendance.snapshot');
        Route::get('/history', [AttendanceReadController::class, 'history'])->whereUuid('business')->middleware('throttle:30,1,attendance-history:')->name('attendance.history');
        Route::get('/restore', [AttendanceReadController::class, 'restore'])->whereUuid('business')->middleware('throttle:10,1,attendance-restore:')->name('attendance.restore');
    });
