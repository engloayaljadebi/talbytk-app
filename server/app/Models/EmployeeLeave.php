<?php

/*
|--------------------------------------------------------------------------
| نموذج إجازة الموظف - EmployeeLeave
|--------------------------------------------------------------------------
|
| المسؤوليات:
| - تمثيل إجازة موظف سجلها المدير مباشرة.
| - دعم أنواع الإجازات الأساسية.
| - حفظ من سجل الإجازة للتدقيق.
|
| ملاحظات:
| - لا توجد حالة موافقة منفصلة.
| - الإجازة ليست إغلاقًا للموقع.
|
*/

namespace App\Models;

use App\Enums\Attendance\LeaveType;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

#[Fillable([
    'business_membership_id',
    'type',
    'starts_on',
    'ends_on',
    'reason',
    'recorded_by_user_id',
])]
class EmployeeLeave extends Model
{
    use HasUuids;

    /**
     * الموظف صاحب الإجازة.
     */
    public function membership(): BelongsTo
    {
        return $this->belongsTo(
            BusinessMembership::class,
            'business_membership_id',
        );
    }

    /**
     * المدير الذي سجل الإجازة.
     */
    public function recordedBy(): BelongsTo
    {
        return $this->belongsTo(
            User::class,
            'recorded_by_user_id',
        );
    }

    /**
     * تحويل أنواع الحقول تلقائيًا.
     */
    protected function casts(): array
    {
        return [
            'type' => LeaveType::class,
            'starts_on' => 'date',
            'ends_on' => 'date',
        ];
    }
}
