<?php

/*
|--------------------------------------------------------------------------
| دوام الموظفين الأسبوعي
|--------------------------------------------------------------------------
|
| المسؤوليات:
| - تخزين دوام كل عضوية موظف بشكل أسبوعي.
| - تمثيل أيام الراحة صراحة.
| - دعم الدوام الليلي بعد منتصف الليل.
| - حفظ نسخ مؤرخة حتى لا تتغير تقارير الماضي.
|
| day_of_week يستخدم معيار ISO:
| 1 = Monday
| 2 = Tuesday
| ...
| 7 = Sunday
|
| ملاحظة:
| - هذا الجدول يخص دوام الموظف، وليس ساعات فتح المحل.
| - ساعات فتح المحل تبقى في business_hours.
|
*/

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * إنشاء جدول دوام الموظفين.
     */
    public function up(): void
    {
        Schema::create('employee_work_schedules', function (Blueprint $table): void {
            $table->uuid('id')->primary();

            // العضوية التي يخصها هذا الدوام.
            $table->uuid('business_membership_id');

            // الموقع الذي يعمل فيه الموظف.
            $table->uuid('business_location_id');

            // اليوم وفق ISO من 1 إلى 7.
            $table->unsignedTinyInteger('day_of_week');

            /*
             * يوم راحة صريح.
             *
             * عند true تكون أوقات البداية والنهاية فارغة.
             */
            $table->boolean('is_rest_day')->default(false);

            // بداية ونهاية الدوام بالتوقيت المحلي للموقع.
            $table->time('starts_at')->nullable();
            $table->time('ends_at')->nullable();

            /*
             * 0 = الانتهاء في اليوم نفسه.
             * 1 = الانتهاء في اليوم التالي.
             */
            $table->unsignedTinyInteger('end_day_offset')->default(0);

            // سريان النسخة الأسبوعية.
            $table->date('effective_from');
            $table->date('effective_to')->nullable();

            $table->timestampsTz();

            $table->foreign('business_membership_id')
                ->references('id')
                ->on('business_memberships')
                ->cascadeOnDelete();

            $table->foreign('business_location_id')
                ->references('id')
                ->on('business_locations')
                ->restrictOnDelete();

            /*
             * صف واحد لكل يوم داخل نسخة الدوام نفسها.
             *
             * تغيير الدوام ينشئ effective_from جديدًا.
             */
            $table->unique(
                [
                    'business_membership_id',
                    'day_of_week',
                    'effective_from',
                ],
                'employee_work_schedules_membership_day_effective_unique',
            );

            $table->index(
                [
                    'business_membership_id',
                    'effective_from',
                    'effective_to',
                ],
                'employee_work_schedules_membership_effective_index',
            );

            $table->index(
                [
                    'business_location_id',
                    'day_of_week',
                ],
                'employee_work_schedules_location_day_index',
            );
        });

        // اليوم يجب أن يكون من 1 إلى 7.
        DB::statement('
            ALTER TABLE employee_work_schedules
            ADD CONSTRAINT employee_work_schedules_day_check
            CHECK (day_of_week BETWEEN 1 AND 7)
        ');

        // الدوام لا يمتد أكثر من يوم واحد بعد منتصف الليل.
        DB::statement('
            ALTER TABLE employee_work_schedules
            ADD CONSTRAINT employee_work_schedules_end_day_offset_check
            CHECK (end_day_offset IN (0, 1))
        ');

        // نطاق السريان يجب أن يكون صحيحًا.
        DB::statement('
            ALTER TABLE employee_work_schedules
            ADD CONSTRAINT employee_work_schedules_effective_range_check
            CHECK (
                effective_to IS NULL
                OR effective_to >= effective_from
            )
        ');

        /*
         * يوم الراحة لا يحمل أوقاتًا.
         * يوم العمل يحمل وقتين صحيحين.
         */
        DB::statement('
            ALTER TABLE employee_work_schedules
            ADD CONSTRAINT employee_work_schedules_rest_or_work_check
            CHECK (
                (
                    is_rest_day = TRUE
                    AND starts_at IS NULL
                    AND ends_at IS NULL
                    AND end_day_offset = 0
                )
                OR
                (
                    is_rest_day = FALSE
                    AND starts_at IS NOT NULL
                    AND ends_at IS NOT NULL
                    AND (
                        (end_day_offset = 0 AND ends_at > starts_at)
                        OR
                        (end_day_offset = 1 AND ends_at <= starts_at)
                    )
                )
            )
        ');
    }

    /**
     * حذف جدول دوام الموظفين.
     */
    public function down(): void
    {
        Schema::dropIfExists('employee_work_schedules');
    }
};
