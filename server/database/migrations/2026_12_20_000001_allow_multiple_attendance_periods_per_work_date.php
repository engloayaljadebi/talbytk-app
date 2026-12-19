<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    private const CONSTRAINT = 'attendance_records_membership_work_date_unique';

    public function up(): void
    {
        if (DB::getDriverName() !== 'pgsql') {
            throw new RuntimeException('PostgreSQL required.');
        }

        DB::statement(
            'ALTER TABLE attendance_records DROP CONSTRAINT IF EXISTS '.self::CONSTRAINT,
        );
    }

    public function down(): void
    {
        if (DB::getDriverName() !== 'pgsql') {
            throw new RuntimeException('PostgreSQL required.');
        }

        $duplicatesExist = DB::table('attendance_records')
            ->select('business_membership_id', 'work_date')
            ->groupBy('business_membership_id', 'work_date')
            ->havingRaw('COUNT(*) > 1')
            ->exists();

        if ($duplicatesExist) {
            throw new RuntimeException(
                'Rollback refused: multiple attendance periods exist for a work date.',
            );
        }

        DB::statement(<<<'SQL'
            ALTER TABLE attendance_records
            ADD CONSTRAINT attendance_records_membership_work_date_unique
            UNIQUE (business_membership_id, work_date)
            SQL);
    }
};
