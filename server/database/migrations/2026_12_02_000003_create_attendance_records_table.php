<?php

/*
|--------------------------------------------------------------------------
| سجلات حضور وانصراف الموظفين
|--------------------------------------------------------------------------
|
| المسؤوليات:
| - تخزين حضور وانصراف الموظف اليومي.
| - حفظ وقت الجهاز ووقت وصول السيرفر للتدقيق.
| - تمييز البصمات الموثوقة من غير الموثوقة.
| - حفظ آخر تصحيح مدير مع السبب والمدقق.
|
| قرارات التصميم:
| - سجل واحد لكل عضوية في اليوم.
| - التصحيحات مدموجة هنا بدل جدول منفصل.
| - الحالة (حاضر/متأخر/غائب) مشتقة وليست مخزنة.
| - الانصراف بعد منتصف الليل يغلق سجل تاريخ الحضور.
|
*/

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * إنشاء جدول سجلات الحضور.
     */
    public function up(): void
    {
        Schema::create('attendance_records', function (Blueprint $table): void {
            $table->uuid('id')->primary();

            // الموظف صاحب السجل.
            $table->uuid('business_membership_id');

            // الموقع الذي تمت فيه البصمة.
            $table->uuid('business_location_id');

            /*
             * التاريخ المحلي للعمل حسب توقيت الموقع.
             *
             * لا نستخدم تاريخ UTC لأنه قد يختلف حول منتصف الليل.
             */
            $table->date('work_date');

            // الوقت الرسمي المعتمد للحضور والانصراف.
            $table->timestampTz('check_in_at');
            $table->timestampTz('check_out_at')->nullable();

            /*
             * الوقت الذي أعلنه جهاز الموظف.
             *
             * يختلف عن received_at عند العمل دون إنترنت.
             */
            $table->timestampTz('check_in_reported_at')->nullable();
            $table->timestampTz('check_out_reported_at')->nullable();

            // الوقت الذي وصلت فيه البصمة إلى السيرفر.
            $table->timestampTz('check_in_received_at')->nullable();
            $table->timestampTz('check_out_received_at')->nullable();

            /*
             * مصدر البصمة:
             * mobile / kiosk / manager / auto
             */
            $table->string('check_in_source', 20);
            $table->string('check_out_source', 20)->nullable();

            /*
             * هل الوقت الرسمي موثوق؟
             *
             * البصمة دون إنترنت تبقى غير موثوقة حتى يعتمدها المدير.
             */
            $table->boolean('check_in_time_trusted')->default(false);
            $table->boolean('check_out_time_trusted')->default(false);

            /*
             * المستخدم الذي نفذ البصمة من التطبيق.
             *
             * في وضع الكشك المشترك يكون هذا المدير،
             * بينما business_membership_id يخص الموظف.
             */
            $table->uuid('recorded_by_user_id')->nullable();

            $table->text('notes')->nullable();

            /*
             * آخر تصحيح مدير.
             *
             * الحقول الثلاثة تظهر معًا أو تغيب معًا.
             */
            $table->uuid('corrected_by_user_id')->nullable();
            $table->text('correction_reason')->nullable();
            $table->timestampTz('corrected_at')->nullable();

            $table->timestampsTz();

            $table->foreign('business_membership_id')
                ->references('id')
                ->on('business_memberships')
                ->restrictOnDelete();

            $table->foreign('business_location_id')
                ->references('id')
                ->on('business_locations')
                ->restrictOnDelete();

            $table->foreign('recorded_by_user_id')
                ->references('id')
                ->on('users')
                ->restrictOnDelete();

            $table->foreign('corrected_by_user_id')
                ->references('id')
                ->on('users')
                ->restrictOnDelete();

            // سجل واحد لكل موظف في اليوم.
            $table->unique(
                [
                    'business_membership_id',
                    'work_date',
                ],
                'attendance_records_membership_work_date_unique',
            );

            // تقارير ساعات فتح الموقع.
            $table->index(
                [
                    'business_location_id',
                    'work_date',
                ],
                'attendance_records_location_work_date_index',
            );
        });

        /*
         * الحضور مطلوب دائمًا.
         * الانصراف اختياري، وإذا وجد يجب أن يكون بعده.
         * المصدر يجب أن يكون معروفًا.
         */
        DB::statement("
            ALTER TABLE attendance_records
            ADD CONSTRAINT attendance_records_punch_check
            CHECK (
                check_in_at IS NOT NULL
                AND check_in_source IN (
                    'mobile',
                    'kiosk',
                    'manager',
                    'auto'
                )
                AND (
                    (
                        check_out_at IS NULL
                        AND check_out_source IS NULL
                    )
                    OR
                    (
                        check_out_at IS NOT NULL
                        AND check_out_source IS NOT NULL
                        AND check_out_source IN (
                            'mobile',
                            'kiosk',
                            'manager',
                            'auto'
                        )
                        AND check_out_at > check_in_at
                    )
                )
            )
        ");

        /*
         * التصحيح إما غائب بالكامل أو مكتمل بالكامل.
         * السبب مطلوب عند وجود تصحيح.
         */
        DB::statement('
            ALTER TABLE attendance_records
            ADD CONSTRAINT attendance_records_correction_check
            CHECK (
                (
                    corrected_by_user_id IS NULL
                    AND correction_reason IS NULL
                    AND corrected_at IS NULL
                )
                OR
                (
                    corrected_by_user_id IS NOT NULL
                    AND correction_reason IS NOT NULL
                    AND char_length(btrim(correction_reason)) > 0
                    AND corrected_at IS NOT NULL
                )
            )
        ');
    }

    /**
     * حذف جدول سجلات الحضور.
     */
    public function down(): void
    {
        Schema::dropIfExists('attendance_records');
    }
};
