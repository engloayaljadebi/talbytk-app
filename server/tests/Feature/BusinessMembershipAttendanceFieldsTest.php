<?php

/*
|--------------------------------------------------------------------------
| اختبارات حقول حضور الموظفين في العضوية
|--------------------------------------------------------------------------
|
| المسؤوليات:
| - التأكد من تخزين PIN الحضور وقفل المحاولات.
| - إخفاء hash الـPIN عن تمثيل النموذج.
| - منع المحاولات السالبة.
| - منع تاريخ مغادرة يسبق تاريخ الانضمام.
|
*/

namespace Tests\Feature;

use App\Models\Business;
use App\Models\BusinessMembership;
use App\Models\User;
use Illuminate\Database\QueryException;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Hash;
use Tests\TestCase;

class BusinessMembershipAttendanceFieldsTest extends TestCase
{
    use RefreshDatabase;

    /**
     * إنشاء عضوية صالحة للاختبار.
     */
    private function createMembership(): BusinessMembership
    {
        $business = Business::create([
            'name' => 'نشاط اختبار حضور الموظفين',
        ]);

        $user = User::factory()->create();

        return $business->memberships()->create([
            'user_id' => $user->id,
            'status' => 'active',
        ]);
    }

    /**
     * يمكن تخزين PIN الحضور وحالة القفل.
     */
    public function test_membership_can_store_attendance_pin_state(): void
    {
        $membership = $this->createMembership();

        $membership->update([
            'attendance_pin_hash' => Hash::make('123456'),
            'attendance_pin_set_at' => now(),
            'attendance_pin_failed_attempts' => 3,
            'attendance_pin_locked_until' => now()->addMinutes(15),
        ]);

        $fresh = $membership->fresh();

        $this->assertTrue(
            Hash::check('123456', $fresh->attendance_pin_hash),
        );
        $this->assertSame(3, $fresh->attendance_pin_failed_attempts);
        $this->assertNotNull($fresh->attendance_pin_set_at);
        $this->assertNotNull($fresh->attendance_pin_locked_until);
    }

    /**
     * hash الـPIN لا يظهر عند تحويل النموذج إلى مصفوفة.
     */
    public function test_attendance_pin_hash_is_hidden(): void
    {
        $membership = $this->createMembership();

        $membership->update([
            'attendance_pin_hash' => Hash::make('123456'),
        ]);

        $this->assertArrayNotHasKey(
            'attendance_pin_hash',
            $membership->fresh()->toArray(),
        );
    }

    /**
     * لا تسمح قاعدة البيانات بعدد محاولات سالب.
     */
    public function test_negative_pin_attempts_are_rejected(): void
    {
        $membership = $this->createMembership();

        $this->expectException(QueryException::class);

        $membership->update([
            'attendance_pin_failed_attempts' => -1,
        ]);
    }

    /**
     * لا يسمح بتاريخ مغادرة يسبق تاريخ الانضمام.
     */
    public function test_left_at_before_joined_at_is_rejected(): void
    {
        $membership = $this->createMembership();

        $this->expectException(QueryException::class);

        $membership->update([
            'status' => 'left',
            'left_at' => $membership->fresh()->joined_at->copy()->subDay(),
        ]);
    }
}
