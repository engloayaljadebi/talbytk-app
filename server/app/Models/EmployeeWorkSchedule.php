<?php

/*
|--------------------------------------------------------------------------
| نموذج دوام الموظف - EmployeeWorkSchedule
|--------------------------------------------------------------------------
|
| المسؤوليات:
| - تمثيل دوام أسبوعي لعضوية موظف في موقع محدد.
| - تمثيل أيام الراحة صراحة.
| - دعم الدوام الليلي بعد منتصف الليل.
| - حفظ نسخ مؤرخة من الدوام.
|
| ملاحظات:
| - هذا الجدول لا يمثل ساعات فتح المحل.
| - ساعات فتح المحل تبقى في BusinessHour.
|
*/

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

#[Fillable([
    'business_membership_id',
    'business_location_id',
    'day_of_week',
    'is_rest_day',
    'starts_at',
    'ends_at',
    'end_day_offset',
    'effective_from',
    'effective_to',
])]
class EmployeeWorkSchedule extends Model
{
    use HasUuids;

    /**
     * العضوية التي يخصها هذا الدوام.
     */
    public function membership(): BelongsTo
    {
        return $this->belongsTo(
            BusinessMembership::class,
            'business_membership_id',
        );
    }

    /**
     * الموقع الذي يعمل فيه الموظف.
     */
    public function location(): BelongsTo
    {
        return $this->belongsTo(
            BusinessLocation::class,
            'business_location_id',
        );
    }

    /**
     * تحويل أنواع الحقول تلقائيًا.
     */
    protected function casts(): array
    {
        return [
            'day_of_week' => 'integer',
            'is_rest_day' => 'boolean',
            'end_day_offset' => 'integer',
            'effective_from' => 'date',
            'effective_to' => 'date',
        ];
    }
}
