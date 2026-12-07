<?php

/*
|--------------------------------------------------------------------------
| اختبارات إجازات الموظفين
|--------------------------------------------------------------------------
|
| المسؤوليات:
| - التأكد من ربط الإجازة بالعضوية والمدير الذي سجلها.
| - منع نهاية إجازة تسبق بدايتها.
| - منع نوع إجازة غير معروف.
| - التأكد من عدم وجود حالة موافقة أو حقول قرار.
|
*/

namespace Tests\Feature;

use App\Enums\Attendance\LeaveType;
use App\Models\Business;
use App\Models\BusinessMembership;
use App\Models\User;
use Illuminate\Database\QueryException;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Str;
use Tests\TestCase;

class EmployeeLeaveConstraintsTest extends TestCase
{
    use RefreshDatabase;

    /**
     * إنشاء عضوية ومدير جاهزين للاختبار.
     *
     * @return array{0: BusinessMembership, 1: User}
     */
    private function createContext(): array
    {
        $business = Business::create([
            'name' => 'نشاط اختبار إجازات الموظفين',
        ]);

        $employee = User::factory()->create();
        $manager = User::factory()->create();

        $membership = $business->memberships()->create([
            'user_id' => $employee->id,
            'status' => 'active',
        ]);

        return [$membership, $manager];
    }

    /**
     * يمكن للمدير تسجيل إجازة مباشرة.
     */
    public function test_manager_can_record_employee_leave(): void
    {
        [$membership, $manager] = $this->createContext();

        $leave = $membership->leaves()->create([
            'type' => 'annual',
            'starts_on' => '2026-12-05',
            'ends_on' => '2026-12-07',
            'reason' => 'إجازة سنوية.',
            'recorded_by_user_id' => $manager->id,
        ]);

        $this->assertTrue($leave->membership->is($membership));
        $this->assertTrue($leave->recordedBy->is($manager));
        $this->assertSame(LeaveType::Annual, $leave->type);
    }

    /**
     * نهاية الإجازة لا تسبق بدايتها.
     */
    public function test_end_before_start_is_rejected(): void
    {
        [$membership, $manager] = $this->createContext();

        $this->expectException(QueryException::class);

        $membership->leaves()->create([
            'type' => 'annual',
            'starts_on' => '2026-12-07',
            'ends_on' => '2026-12-05',
            'recorded_by_user_id' => $manager->id,
        ]);
    }

    /**
     * نوع الإجازة يجب أن يكون معروفًا.
     */
    public function test_invalid_leave_type_is_rejected(): void
    {
        [$membership, $manager] = $this->createContext();

        $this->expectException(QueryException::class);

        DB::table('employee_leaves')->insert([
            'id' => (string) Str::uuid(),
            'business_membership_id' => $membership->id,
            'type' => 'vacation',
            'starts_on' => '2026-12-05',
            'ends_on' => '2026-12-07',
            'recorded_by_user_id' => $manager->id,
            'created_at' => now(),
            'updated_at' => now(),
        ]);
    }

    /**
     * لا تقبل إجازة بلا مدير مسجل.
     */
    public function test_leave_without_recorder_is_rejected(): void
    {
        [$membership] = $this->createContext();

        $this->expectException(QueryException::class);

        $membership->leaves()->create([
            'type' => 'annual',
            'starts_on' => '2026-12-05',
            'ends_on' => '2026-12-07',
        ]);
    }

    /**
     * لا توجد حالة موافقة أو حقول قرار في الجدول.
     */
    public function test_leave_table_has_no_approval_columns(): void
    {
        foreach ([
            'status',
            'decided_by_user_id',
            'decided_at',
            'decision_note',
        ] as $column) {
            $this->assertFalse(
                Schema::hasColumn('employee_leaves', $column),
                "العمود {$column} يجب ألا يكون موجودًا.",
            );
        }
    }
}
