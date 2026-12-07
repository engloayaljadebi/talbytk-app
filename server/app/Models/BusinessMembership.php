<?php

/*
|--------------------------------------------------------------------------
| نموذج عضوية النشاط - BusinessMembership
|--------------------------------------------------------------------------
|
| المسؤوليات:
| - ربط مستخدم واحد بنشاط تجاري واحد.
| - تمثيل حالة العضوية داخل النشاط.
| - ربط العضوية بالأدوار مثل owner وmanager.
| - الاحتفاظ بتاريخ الانضمام والمغادرة.
| - تخزين PIN الحضور وقفل المحاولات.
|
| ملاحظات:
| - بيانات المستخدم لا تتكرر هنا.
| - بيانات النشاط لا تتكرر هنا.
| - الدور لا يخزن مباشرة في هذا الجدول.
| - PIN الحضور يخص العضوية وليس حساب المستخدم العام.
|
*/

namespace App\Models;

use Illuminate\Database\Eloquent\Attributes\Fillable;
use Illuminate\Database\Eloquent\Attributes\Hidden;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;

#[Fillable([
    'user_id',
    'business_id',
    'status',
    'joined_at',
    'left_at',
    'attendance_pin_hash',
    'attendance_pin_set_at',
    'attendance_pin_failed_attempts',
    'attendance_pin_locked_until',
])]
#[Hidden([
    'attendance_pin_hash',
])]
class BusinessMembership extends Model
{
    use HasUuids;

    /**
     * المستخدم صاحب العضوية.
     */
    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    /**
     * النشاط الذي تنتمي إليه العضوية.
     */
    public function business(): BelongsTo
    {
        return $this->belongsTo(Business::class);
    }

    /**
     * الأدوار الممنوحة لهذه العضوية.
     *
     * مثل:
     * owner
     * manager
     * staff
     */
    public function roles(): BelongsToMany
    {
        return $this->belongsToMany(
            BusinessRole::class,
            'membership_roles',
            'membership_id',
            'role_code',
            'id',
            'code',
        )->withPivot([
            'assigned_by_membership_id',
            'assigned_at',
        ]);
    }

    /**
     * نسخ دوام الموظف المؤرخة.
     */
    public function workSchedules(): HasMany
    {
        return $this->hasMany(
            EmployeeWorkSchedule::class,
            'business_membership_id',
        );
    }

    /**
     * سجلات حضور الموظف.
     */
    public function attendanceRecords(): HasMany
    {
        return $this->hasMany(
            AttendanceRecord::class,
            'business_membership_id',
        );
    }

    /**
     * إجازات الموظف.
     */
    public function leaves(): HasMany
    {
        return $this->hasMany(
            EmployeeLeave::class,
            'business_membership_id',
        );
    }

    /**
     * تحويل حقول التاريخ والقيم الرقمية تلقائيًا.
     */
    protected function casts(): array
    {
        return [
            'joined_at' => 'datetime',
            'left_at' => 'datetime',
            'attendance_pin_set_at' => 'datetime',
            'attendance_pin_failed_attempts' => 'integer',
            'attendance_pin_locked_until' => 'datetime',
        ];
    }
}
