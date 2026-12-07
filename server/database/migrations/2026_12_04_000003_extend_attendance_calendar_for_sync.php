<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        if (DB::getDriverName() !== 'pgsql') {
            throw new RuntimeException('PostgreSQL required.');
        }

        DB::statement(<<<'SQL'
            ALTER TABLE employee_work_schedules
                ADD COLUMN version bigint NOT NULL DEFAULT 1,
                ADD CONSTRAINT employee_work_schedules_version_check CHECK (version >= 1)
            SQL);
        DB::statement(<<<'SQL'
            ALTER TABLE employee_leaves
                ADD COLUMN version bigint NOT NULL DEFAULT 1,
                ADD COLUMN deleted_at timestamptz NULL,
                ADD CONSTRAINT employee_leaves_version_check CHECK (version >= 1)
            SQL);
        DB::statement(<<<'SQL'
            CREATE INDEX employee_leaves_active_dates_index
                ON employee_leaves (business_membership_id, starts_on, ends_on)
                WHERE deleted_at IS NULL
            SQL);
    }

    public function down(): void
    {
        if (DB::getDriverName() !== 'pgsql') {
            throw new RuntimeException('PostgreSQL required.');
        }
        DB::statement('LOCK TABLE employee_work_schedules, employee_leaves IN ACCESS EXCLUSIVE MODE');
        if (DB::table('employee_work_schedules')->where('version', '<>', 1)->exists()
            || DB::table('employee_leaves')->where('version', '<>', 1)->orWhereNotNull('deleted_at')->exists()) {
            throw new RuntimeException('Rollback refused: schedule or leave synchronization metadata exists.');
        }
        DB::statement('DROP INDEX employee_leaves_active_dates_index');
        DB::statement('ALTER TABLE employee_leaves DROP CONSTRAINT employee_leaves_version_check, DROP COLUMN deleted_at, DROP COLUMN version');
        DB::statement('ALTER TABLE employee_work_schedules DROP CONSTRAINT employee_work_schedules_version_check, DROP COLUMN version');
    }
};
