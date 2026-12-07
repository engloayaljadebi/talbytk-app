<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        if (DB::getDriverName() !== 'pgsql') {
            throw new RuntimeException('Attendance PIN migration requires PostgreSQL.');
        }

        // Version zero means no credential has been issued under the new protocol.
        DB::statement('ALTER TABLE business_memberships ADD COLUMN attendance_pin_version bigint NOT NULL DEFAULT 0');
        DB::statement('ALTER TABLE business_memberships ADD CONSTRAINT business_memberships_pin_version_check CHECK (attendance_pin_version >= 0)');
    }

    public function down(): void
    {
        if (DB::getDriverName() !== 'pgsql') {
            throw new RuntimeException('Attendance PIN migration requires PostgreSQL.');
        }

        DB::statement('LOCK TABLE business_memberships IN ACCESS EXCLUSIVE MODE');
        if (DB::table('business_memberships')->where('attendance_pin_version', '>', 0)->exists()) {
            throw new RuntimeException('Rollback refused: attendance PIN versions have been issued.');
        }
        DB::statement('ALTER TABLE business_memberships DROP CONSTRAINT business_memberships_pin_version_check, DROP COLUMN attendance_pin_version');
    }
};
