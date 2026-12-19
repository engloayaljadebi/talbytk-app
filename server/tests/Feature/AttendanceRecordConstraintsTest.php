<?php

/*
|--------------------------------------------------------------------------
| اختبارات سجلات الحضور
|--------------------------------------------------------------------------
|
| المسؤوليات:
| - التأكد من ربط السجل بالعضوية والموقع.
| - السماح بفترات متعددة في التاريخ نفسه.
| - منع انصراف يسبق الحضور.
| - منع المصادر غير المعروفة.
| - منع تصحيح ناقص أو بلا سبب.
| - التأكد من دمج التصحيحات وعدم وجود جدول منفصل.
|
*/

namespace Tests\Feature;

use App\Enums\Attendance\AttendanceSource;
use App\Models\Business;
use App\Models\BusinessLocation;
use App\Models\BusinessMembership;
use App\Models\User;
use Illuminate\Database\QueryException;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Str;
use Tests\TestCase;

class AttendanceRecordConstraintsTest extends TestCase
{
    use RefreshDatabase;

    /**
     * إنشاء عضوية وموقع ومدير جاهزين للاختبار.
     *
     * @return array{0: BusinessMembership, 1: BusinessLocation, 2: User}
     */
    private function createContext(): array
    {
        $business = Business::create([
            'name' => 'نشاط اختبار سجلات الحضور',
        ]);

        $location = $business->locations()->create([
            'name' => 'الفرع الرئيسي',
            'type' => 'branch',
            'timezone' => 'Asia/Aden',
            'country_code' => 'YE',
        ]);

        $employee = User::factory()->create();
        $manager = User::factory()->create();

        $membership = $business->memberships()->create([
            'user_id' => $employee->id,
            'status' => 'active',
        ]);

        return [$membership, $location, $manager];
    }

    /**
     * يمكن إنشاء سجل حضور مرتبط بالعضوية والموقع والمدير.
     */
    public function test_attendance_record_can_be_created(): void
    {
        [$membership, $location, $manager] = $this->createContext();

        $record = $membership->attendanceRecords()->create([
            'business_location_id' => $location->id,
            'work_date' => '2026-12-02',
            'check_in_at' => '2026-12-02 08:00:00',
            'check_in_reported_at' => '2026-12-02 07:59:00',
            'check_in_received_at' => '2026-12-02 08:00:05',
            'check_in_source' => 'kiosk',
            'check_in_time_trusted' => true,
            'recorded_by_user_id' => $manager->id,
        ]);

        $this->assertTrue($record->membership->is($membership));
        $this->assertTrue($record->location->is($location));
        $this->assertTrue($record->recordedBy->is($manager));
        $this->assertSame(
            AttendanceSource::Kiosk,
            $record->check_in_source,
        );
        $this->assertTrue($record->check_in_time_trusted);
        $this->assertFalse($record->fresh()->check_out_time_trusted);
    }

    /**
     * يسمح بفترات متعددة للموظف في تاريخ العمل نفسه.
     */
    public function test_multiple_period_records_for_membership_work_date_are_allowed(): void
    {
        [$membership, $location, $manager] = $this->createContext();

        $data = [
            'business_location_id' => $location->id,
            'work_date' => '2026-12-02',
            'check_in_at' => '2026-12-02 08:00:00',
            'check_in_source' => 'kiosk',
            'recorded_by_user_id' => $manager->id,
        ];

        $first = $membership->attendanceRecords()->create($data);
        $second = $membership->attendanceRecords()->create([
            ...$data,
            'check_in_at' => '2026-12-02 12:30:00',
        ]);

        $this->assertNotSame($first->id, $second->id);
        $this->assertSame(
            substr((string) $first->work_date, 0, 10),
            substr((string) $second->work_date, 0, 10),
        );
        $this->assertSame(
            2,
            $membership->attendanceRecords()
                ->whereDate('work_date', '2026-12-02')
                ->count(),
        );
    }

    /**
     * الانصراف يجب أن يكون بعد الحضور.
     */
    public function test_check_out_before_check_in_is_rejected(): void
    {
        [$membership, $location, $manager] = $this->createContext();

        $this->expectException(QueryException::class);

        $membership->attendanceRecords()->create([
            'business_location_id' => $location->id,
            'work_date' => '2026-12-02',
            'check_in_at' => '2026-12-02 08:00:00',
            'check_out_at' => '2026-12-02 07:00:00',
            'check_in_source' => 'kiosk',
            'check_out_source' => 'kiosk',
            'recorded_by_user_id' => $manager->id,
        ]);
    }

    /**
     * لا يقبل انصرافًا بلا مصدر.
     */
    public function test_check_out_without_source_is_rejected(): void
    {
        [$membership, $location, $manager] = $this->createContext();

        $this->expectException(QueryException::class);

        $membership->attendanceRecords()->create([
            'business_location_id' => $location->id,
            'work_date' => '2026-12-02',
            'check_in_at' => '2026-12-02 08:00:00',
            'check_out_at' => '2026-12-02 16:00:00',
            'check_in_source' => 'kiosk',
            'recorded_by_user_id' => $manager->id,
        ]);
    }

    /**
     * مصدر البصمة يجب أن يكون معروفًا.
     */
    public function test_invalid_source_is_rejected(): void
    {
        [$membership, $location, $manager] = $this->createContext();

        $this->expectException(QueryException::class);

        DB::table('attendance_records')->insert([
            'id' => (string) Str::uuid(),
            'business_membership_id' => $membership->id,
            'business_location_id' => $location->id,
            'work_date' => '2026-12-02',
            'check_in_at' => now(),
            'check_in_source' => 'unknown',
            'recorded_by_user_id' => $manager->id,
            'created_at' => now(),
            'updated_at' => now(),
        ]);
    }

    /**
     * التصحيح بلا سبب مرفوض.
     */
    public function test_correction_without_reason_is_rejected(): void
    {
        [$membership, $location, $manager] = $this->createContext();

        $record = $membership->attendanceRecords()->create([
            'business_location_id' => $location->id,
            'work_date' => '2026-12-02',
            'check_in_at' => '2026-12-02 08:00:00',
            'check_in_source' => 'kiosk',
            'recorded_by_user_id' => $manager->id,
        ]);

        $this->expectException(QueryException::class);

        $record->update([
            'corrected_by_user_id' => $manager->id,
            'corrected_at' => now(),
        ]);
    }

    /**
     * يمكن حفظ تصحيح مكتمل مع السبب.
     */
    public function test_complete_correction_is_allowed(): void
    {
        [$membership, $location, $manager] = $this->createContext();

        $record = $membership->attendanceRecords()->create([
            'business_location_id' => $location->id,
            'work_date' => '2026-12-02',
            'check_in_at' => '2026-12-02 08:00:00',
            'check_in_source' => 'kiosk',
            'recorded_by_user_id' => $manager->id,
        ]);

        $record->update([
            'check_in_at' => '2026-12-02 07:30:00',
            'corrected_by_user_id' => $manager->id,
            'correction_reason' => 'تصحيح وقت الحضور بعد مراجعة الكاميرا.',
            'corrected_at' => now(),
        ]);

        $fresh = $record->fresh();

        $this->assertTrue($fresh->correctedBy->is($manager));
        $this->assertNotNull($fresh->correction_reason);
        $this->assertNotNull($fresh->corrected_at);
    }

    /**
     * لا يوجد جدول تصحيحات منفصل بعد دمجها في السجل.
     */
    public function test_attendance_corrections_table_does_not_exist(): void
    {
        $this->assertFalse(
            Schema::hasTable('attendance_corrections'),
        );
    }
}
