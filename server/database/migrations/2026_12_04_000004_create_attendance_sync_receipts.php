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
            CREATE TABLE attendance_sync_receipts (
                business_id uuid NOT NULL REFERENCES businesses(id) ON DELETE RESTRICT,
                actor_user_id uuid NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
                idempotency_key varchar(80) NOT NULL,
                client_attendance_id uuid NOT NULL,
                operation varchar(16) NOT NULL CHECK (operation IN ('check_in','check_out')),
                payload_sha256 varchar(64) NOT NULL CHECK (payload_sha256 ~ '^[0-9a-f]{64}$'),
                attendance_record_id uuid NOT NULL REFERENCES attendance_records(id) ON DELETE RESTRICT,
                accepted_version bigint NOT NULL CHECK (accepted_version >= 1),
                accepted_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP,
                CONSTRAINT attendance_sync_receipts_pk PRIMARY KEY (business_id, actor_user_id, idempotency_key),
                CONSTRAINT attendance_sync_receipts_key_check CHECK (
                    idempotency_key = 'attendance:' || operation || ':' || client_attendance_id::text
                ),
                CONSTRAINT attendance_sync_receipts_event_unique UNIQUE (attendance_record_id, operation)
            )
            SQL);
    }

    public function down(): void
    {
        if (DB::getDriverName() !== 'pgsql') {
            throw new RuntimeException('PostgreSQL required.');
        }
        DB::statement('LOCK TABLE attendance_sync_receipts IN ACCESS EXCLUSIVE MODE');
        if (DB::table('attendance_sync_receipts')->exists()) {
            throw new RuntimeException('Rollback refused: accepted attendance receipts exist.');
        }
        DB::statement('DROP TABLE attendance_sync_receipts');
    }
};
