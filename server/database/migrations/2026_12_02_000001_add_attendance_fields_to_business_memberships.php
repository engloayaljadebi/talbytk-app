<?php

/*
|--------------------------------------------------------------------------
| حقول حضور الموظفين في العضوية
|--------------------------------------------------------------------------
|
| المسؤوليات:
| - تخزين PIN الحضور لكل عضوية بشكل آمن.
| - تتبع المحاولات الفاشلة ونافذة القفل.
| - منع تاريخ مغادرة يسبق تاريخ الانضمام.
|
| سبب وجود PIN هنا:
| - العضوية تمثل علاقة التوظيف داخل نشاط محدد.
| - المستخدم قد يعمل في أكثر من نشاط.
| - users.password مخصص لتسجيل الدخول وليس للحضور.
|
*/

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * إضافة حقول PIN وقفل المحاولات إلى عضويات الأنشطة.
     */
    public function up(): void
    {
        Schema::table('business_memberships', function (Blueprint $table): void {
            $table->string('attendance_pin_hash', 255)->nullable();
            $table->timestampTz('attendance_pin_set_at')->nullable();
            $table->unsignedSmallInteger('attendance_pin_failed_attempts')->default(0);
            $table->timestampTz('attendance_pin_locked_until')->nullable();
        });

        /*
         * تاريخ المغادرة لا يمكن أن يسبق تاريخ الانضمام.
         *
         * هذا قيد تكاملي صغير، وليس عمودًا جديدًا.
         */
        DB::statement('
            ALTER TABLE business_memberships
            ADD CONSTRAINT business_memberships_joined_left_check
            CHECK (left_at IS NULL OR left_at >= joined_at)
        ');

        /*
         * PostgreSQL لا يدعم unsigned، لذلك نمنع القيم السالبة صراحة.
         */
        DB::statement('
            ALTER TABLE business_memberships
            ADD CONSTRAINT business_memberships_pin_attempts_check
            CHECK (attendance_pin_failed_attempts >= 0)
        ');
    }

    /**
     * إزالة الحقول والقيود بعكس الترتيب.
     */
    public function down(): void
    {
        DB::statement('
            ALTER TABLE business_memberships
            DROP CONSTRAINT IF EXISTS business_memberships_pin_attempts_check
        ');

        DB::statement('
            ALTER TABLE business_memberships
            DROP CONSTRAINT IF EXISTS business_memberships_joined_left_check
        ');

        Schema::table('business_memberships', function (Blueprint $table): void {
            $table->dropColumn([
                'attendance_pin_hash',
                'attendance_pin_set_at',
                'attendance_pin_failed_attempts',
                'attendance_pin_locked_until',
            ]);
        });
    }
};
