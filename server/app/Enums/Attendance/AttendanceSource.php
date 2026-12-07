<?php

namespace App\Enums\Attendance;

/**
 * مصدر بصمة الحضور أو الانصراف.
 */
enum AttendanceSource: string
{
    case Mobile = 'mobile';
    case Kiosk = 'kiosk';
    case Manager = 'manager';
    case Auto = 'auto';
}
