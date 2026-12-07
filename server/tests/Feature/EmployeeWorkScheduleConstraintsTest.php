<?php

/*
|--------------------------------------------------------------------------
| اختبارات دوام الموظفين
|--------------------------------------------------------------------------
|
| المسؤوليات:
| - التأكد من ربط الدوام بالعضوية والموقع.
| - السماح بأيام الراحة الصريحة.
| - منع أوقات ناقصة في يوم العمل.
| - دعم الدوام الليلي بعد منتصف الليل.
| - منع الأيام والفترات والنطاقات غير الصحيحة.
| - منع تكرار اليوم نفسه داخل النسخة نفسها.
|
*/

namespace Tests\Feature;

use App\Models\Business;
use App\Models\BusinessLocation;
use App\Models\BusinessMembership;
use App\Models\User;
use Illuminate\Database\QueryException;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class EmployeeWorkScheduleConstraintsTest extends TestCase
{
    use RefreshDatabase;

    /**
     * إنشاء عضوية وموقع جاهزين لاختبارات الدوام.
     *
     * @return array{0: BusinessMembership, 1: BusinessLocation}
     */
    private function createContext(): array
    {
        $business = Business::create([
            'name' => 'نشاط اختبار دوام الموظفين',
        ]);

        $location = $business->locations()->create([
            'name' => 'الفرع الرئيسي',
            'type' => 'branch',
            'timezone' => 'Asia/Aden',
            'country_code' => 'YE',
        ]);

        $user = User::factory()->create();

        $membership = $business->memberships()->create([
            'user_id' => $user->id,
            'status' => 'active',
        ]);

        return [$membership, $location];
    }

    /**
     * يمكن إنشاء يوم عمل مرتبط بالعضوية والموقع.
     */
    public function test_membership_can_have_work_schedule(): void
    {
        [$membership, $location] = $this->createContext();

        $schedule = $membership->workSchedules()->create([
            'business_location_id' => $location->id,
            'day_of_week' => 1,
            'is_rest_day' => false,
            'starts_at' => '08:00:00',
            'ends_at' => '16:00:00',
            'end_day_offset' => 0,
            'effective_from' => '2026-12-01',
        ]);

        $this->assertTrue($schedule->membership->is($membership));
        $this->assertTrue($schedule->location->is($location));
        $this->assertFalse($schedule->is_rest_day);
    }

    /**
     * يمكن تمثيل يوم راحة صراحة دون أوقات.
     */
    public function test_rest_day_has_no_times(): void
    {
        [$membership, $location] = $this->createContext();

        $schedule = $membership->workSchedules()->create([
            'business_location_id' => $location->id,
            'day_of_week' => 5,
            'is_rest_day' => true,
            'starts_at' => null,
            'ends_at' => null,
            'end_day_offset' => 0,
            'effective_from' => '2026-12-01',
        ]);

        $this->assertTrue($schedule->is_rest_day);
        $this->assertNull($schedule->starts_at);
        $this->assertNull($schedule->ends_at);
    }

    /**
     * يوم العمل لا يقبل أوقاتًا فارغة.
     */
    public function test_work_day_without_times_is_rejected(): void
    {
        [$membership, $location] = $this->createContext();

        $this->expectException(QueryException::class);

        $membership->workSchedules()->create([
            'business_location_id' => $location->id,
            'day_of_week' => 1,
            'is_rest_day' => false,
            'starts_at' => null,
            'ends_at' => null,
            'end_day_offset' => 0,
            'effective_from' => '2026-12-01',
        ]);
    }

    /**
     * يوم الراحة لا يقبل أوقات عمل.
     */
    public function test_rest_day_with_times_is_rejected(): void
    {
        [$membership, $location] = $this->createContext();

        $this->expectException(QueryException::class);

        $membership->workSchedules()->create([
            'business_location_id' => $location->id,
            'day_of_week' => 5,
            'is_rest_day' => true,
            'starts_at' => '08:00:00',
            'ends_at' => '16:00:00',
            'end_day_offset' => 0,
            'effective_from' => '2026-12-01',
        ]);
    }

    /**
     * رقم اليوم يجب أن يكون من 1 إلى 7.
     */
    public function test_invalid_day_of_week_is_rejected(): void
    {
        [$membership, $location] = $this->createContext();

        $this->expectException(QueryException::class);

        $membership->workSchedules()->create([
            'business_location_id' => $location->id,
            'day_of_week' => 8,
            'is_rest_day' => false,
            'starts_at' => '08:00:00',
            'ends_at' => '16:00:00',
            'end_day_offset' => 0,
            'effective_from' => '2026-12-01',
        ]);
    }

    /**
     * في اليوم نفسه لا يمكن أن تكون النهاية قبل البداية.
     */
    public function test_invalid_same_day_interval_is_rejected(): void
    {
        [$membership, $location] = $this->createContext();

        $this->expectException(QueryException::class);

        $membership->workSchedules()->create([
            'business_location_id' => $location->id,
            'day_of_week' => 1,
            'is_rest_day' => false,
            'starts_at' => '20:00:00',
            'ends_at' => '02:00:00',
            'end_day_offset' => 0,
            'effective_from' => '2026-12-01',
        ]);
    }

    /**
     * يدعم الدوام الممتد بعد منتصف الليل.
     */
    public function test_overnight_interval_is_allowed(): void
    {
        [$membership, $location] = $this->createContext();

        $schedule = $membership->workSchedules()->create([
            'business_location_id' => $location->id,
            'day_of_week' => 1,
            'is_rest_day' => false,
            'starts_at' => '20:00:00',
            'ends_at' => '02:00:00',
            'end_day_offset' => 1,
            'effective_from' => '2026-12-01',
        ]);

        $this->assertSame(1, $schedule->end_day_offset);
    }

    /**
     * لا يسمح بتكرار اليوم نفسه داخل النسخة نفسها.
     */
    public function test_duplicate_day_in_same_effective_version_is_rejected(): void
    {
        [$membership, $location] = $this->createContext();

        $data = [
            'business_location_id' => $location->id,
            'day_of_week' => 1,
            'is_rest_day' => false,
            'starts_at' => '08:00:00',
            'ends_at' => '16:00:00',
            'end_day_offset' => 0,
            'effective_from' => '2026-12-01',
        ];

        $membership->workSchedules()->create($data);

        $this->expectException(QueryException::class);

        $membership->workSchedules()->create($data);
    }

    /**
     * نهاية السريان لا تسبق بدايته.
     */
    public function test_effective_to_before_effective_from_is_rejected(): void
    {
        [$membership, $location] = $this->createContext();

        $this->expectException(QueryException::class);

        $membership->workSchedules()->create([
            'business_location_id' => $location->id,
            'day_of_week' => 1,
            'is_rest_day' => false,
            'starts_at' => '08:00:00',
            'ends_at' => '16:00:00',
            'end_day_offset' => 0,
            'effective_from' => '2026-12-10',
            'effective_to' => '2026-12-01',
        ]);
    }
}
