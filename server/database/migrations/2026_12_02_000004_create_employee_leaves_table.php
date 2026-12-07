<?php

/*
|--------------------------------------------------------------------------
| إجازات الموظفين
|--------------------------------------------------------------------------
|
| المسؤوليات:
| - تسجيل إجازة موظف مباشرة بواسطة المدير.
| - دعم أنواع الإجازات الأساسية.
| - حفظ من سجل الإجازة للتدقيق.
|
| قرارات التصميم:
| - لا توجد حالة موافقة: المدير يسجل الإجازة مباشرة.
| - لا توجد أرصدة أو خصومات؛ خارج النطاق.
| - الإجازة ليست إغلاقًا للموقع؛ إغلاق الموقع في business_day_overrides.
|
*/

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * إنشاء جدول إجازات الموظفين.
     */
    public function up(): void
    {
        Schema::create('employee_leaves', function (Blueprint $table): void {
            $table->uuid('id')->primary();

            // الموظف صاحب الإجازة.
            $table->uuid('business_membership_id');

            /*
             * نوع الإجازة:
             * annual / sick / unpaid / other
             */
            $table->string('type', 30);

            // الإجازة تشمل هذين التاريخين.
            $table->date('starts_on');
            $table->date('ends_on');

            $table->text('reason')->nullable();

            /*
             * المدير الذي سجل الإجازة.
             *
             * لا توجد حالة موافقة منفصلة.
             */
            $table->uuid('recorded_by_user_id');

            $table->timestampsTz();

            $table->foreign('business_membership_id')
                ->references('id')
                ->on('business_memberships')
                ->restrictOnDelete();

            $table->foreign('recorded_by_user_id')
                ->references('id')
                ->on('users')
                ->restrictOnDelete();

            $table->index(
                [
                    'business_membership_id',
                    'starts_on',
                    'ends_on',
                ],
                'employee_leaves_membership_dates_index',
            );
        });

        // نوع الإجازة يجب أن يكون معروفًا.
        DB::statement("
            ALTER TABLE employee_leaves
            ADD CONSTRAINT employee_leaves_type_check
            CHECK (type IN ('annual', 'sick', 'unpaid', 'other'))
        ");

        // نهاية الإجازة لا تسبق بدايتها.
        DB::statement('
            ALTER TABLE employee_leaves
            ADD CONSTRAINT employee_leaves_range_check
            CHECK (ends_on >= starts_on)
        ');
    }

    /**
     * حذف جدول إجازات الموظفين.
     */
    public function down(): void
    {
        Schema::dropIfExists('employee_leaves');
    }
};
