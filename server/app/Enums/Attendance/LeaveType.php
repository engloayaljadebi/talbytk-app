<?php

namespace App\Enums\Attendance;

/**
 * أنواع إجازات الموظفين المدعومة.
 */
enum LeaveType: string
{
    case Annual = 'annual';
    case Sick = 'sick';
    case Unpaid = 'unpaid';
    case Other = 'other';
}
