<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    private const INDEX_NAME = 'business_memberships_one_current_per_user_unique';

    public function up(): void
    {
        if (DB::getDriverName() !== 'pgsql') {
            throw new RuntimeException('PostgreSQL required.');
        }

        $duplicate = DB::table('business_memberships')
            ->select('user_id')
            ->where('status', '<>', 'left')
            ->whereNull('left_at')
            ->groupBy('user_id')
            ->havingRaw('COUNT(*) > 1')
            ->first();

        if ($duplicate !== null) {
            throw new RuntimeException(
                'Cannot enforce one current business per user: existing active or suspended memberships conflict.'
            );
        }

        DB::statement(<<<'SQL'
            CREATE UNIQUE INDEX business_memberships_one_current_per_user_unique
            ON business_memberships (user_id)
            WHERE status <> 'left' AND left_at IS NULL
            SQL);
    }

    public function down(): void
    {
        if (DB::getDriverName() !== 'pgsql') {
            throw new RuntimeException('PostgreSQL required.');
        }

        DB::statement('DROP INDEX IF EXISTS '.self::INDEX_NAME);
    }
};
