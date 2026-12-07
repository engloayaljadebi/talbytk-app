<?php

/*
|--------------------------------------------------------------------------
| نموذج سجل الحضور - AttendanceRecord
|--------------------------------------------------------------------------
|
| المسؤوليات:
| - تمثيل حضور وانصراف موظف في يوم عمل.
| - حفظ وقت الجهاز ووقت وصول السيرفر للتدقيق.
| - تمييز الوقت الموثوق من غير الموثوق.
| - حفظ آخر تصحيح مدير مع السبب.
|
| ملاحظات:
| - سجل واحد لكل عضوية في اليوم.
| - الحالة (حاضر/متأخر/غائب) مشتقة وليست مخزنة.
| - التصحيحات مدموجة في هذا النموذج.
|
*/

namespace App\Models;

use App\Enums\Attendance\AttendanceSource;
use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

#[Fillable([
    'business_membership_id',
    'business_location_id',
    'work_date',
    'check_in_at',
    'check_out_at',
    'check_in_reported_at',
    'check_out_reported_at',
    'check_in_received_at',
    'check_out_received_at',
    'check_in_source',
    'check_out_source',
    'check_in_time_trusted',
    'check_out_time_trusted',
    'recorded_by_user_id',
    'notes',
    'corrected_by_user_id',
    'correction_reason',
    'corrected_at',
])]
class AttendanceRecord extends Model
{
    use HasUuids;

    /**
     * الموظف صاحب السجل.
     */
    public function membership(): BelongsTo
    {
        return $this->belongsTo(
            BusinessMembership::class,
            'business_membership_id',
        );
    }

    /**
     * الموقع الذي تمت فيه البصمة.
     */
    public function location(): BelongsTo
    {
        return $this->belongsTo(
            BusinessLocation::class,
            'business_location_id',
        );
    }

    /**
     * المستخدم الذي نفذ البصمة من التطبيق.
     *
     * في الكشك المشترك يكون المدير غالبًا.
     */
    public function recordedBy(): BelongsTo
    {
        return $this->belongsTo(
            User::class,
            'recorded_by_user_id',
        );
    }

    /**
     * المدير الذي صحح السجل.
     */
    public function correctedBy(): BelongsTo
    {
        return $this->belongsTo(
            User::class,
            'corrected_by_user_id',
        );
    }

    /**
     * تحويل أنواع الحقول تلقائيًا.
     */
    protected function casts(): array
    {
        return [
            'work_date' => 'date',
            'check_in_at' => 'datetime',
            'check_out_at' => 'datetime',
            'check_in_reported_at' => 'datetime',
            'check_out_reported_at' => 'datetime',
            'check_in_received_at' => 'datetime',
            'check_out_received_at' => 'datetime',
            'check_in_source' => AttendanceSource::class,
            'check_out_source' => AttendanceSource::class,
            'check_in_time_trusted' => 'boolean',
            'check_out_time_trusted' => 'boolean',
            'corrected_at' => 'datetime',
        ];
    }
}
