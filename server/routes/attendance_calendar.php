<?php

use App\Http\Controllers\Api\V1\Attendance\AttendanceCalendarController;
use Illuminate\Support\Facades\Route;

Route::prefix('v1/businesses/{business}/attendance/memberships/{membership}')
    ->middleware(['auth:sanctum', 'throttle:120,1', 'active.user', 'throttle:30,1,attendance-calendar-write:'])
    ->group(function (): void {
        Route::post('/schedules', [AttendanceCalendarController::class, 'createSchedule'])->whereUuid('business')->whereUuid('membership')->name('attendance.calendar.schedule.create');
        Route::post('/schedules/{schedule}/revise', [AttendanceCalendarController::class, 'reviseSchedule'])->whereUuid('business')->whereUuid('membership')->whereUuid('schedule')->name('attendance.calendar.schedule.revise');
        Route::post('/leaves', [AttendanceCalendarController::class, 'createLeave'])->whereUuid('business')->whereUuid('membership')->name('attendance.calendar.leave.create');
        Route::post('/leaves/{leave}/cancel', [AttendanceCalendarController::class, 'cancelLeave'])->whereUuid('business')->whereUuid('membership')->whereUuid('leave')->name('attendance.calendar.leave.cancel');
    });
