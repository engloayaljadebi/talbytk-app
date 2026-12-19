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

        DB::statement('LOCK TABLE attendance_records IN ACCESS EXCLUSIVE MODE');
        DB::statement(
            'ALTER TABLE attendance_records DISABLE TRIGGER attendance_records_preserve_event_evidence_trigger',
        );
        DB::statement(<<<'SQL'
            UPDATE attendance_records
            SET
                check_in_at = COALESCE(check_in_at, check_in_reported_at),
                check_in_time_trusted = true,
                check_in_approval_status = 'approved',
                check_in_approved_by_user_id = recorded_by_user_id,
                check_in_approved_at = COALESCE(check_in_reported_at, check_in_at),
                requires_review = (
                    check_out_source IS NOT NULL
                    AND (
                        check_out_reported_at IS NULL
                        OR COALESCE(check_in_reported_at, check_in_at) IS NULL
                        OR check_out_reported_at <= COALESCE(check_in_reported_at, check_in_at)
                    )
                )
            WHERE check_in_approval_status = 'pending'
              AND check_in_reported_at IS NOT NULL
              AND check_in_received_at IS NOT NULL
              AND recorded_by_user_id IS NOT NULL
            SQL);
        DB::statement(<<<'SQL'
            UPDATE attendance_records
            SET
                check_out_at = check_out_reported_at,
                check_out_time_trusted = true,
                check_out_approval_status = 'approved',
                check_out_approved_by_user_id = recorded_by_user_id,
                check_out_approved_at = check_out_reported_at,
                requires_review = false
            WHERE check_out_approval_status = 'pending'
              AND check_out_source IS NOT NULL
              AND check_out_reported_at IS NOT NULL
              AND check_in_at IS NOT NULL
              AND check_out_reported_at > check_in_at
              AND recorded_by_user_id IS NOT NULL
            SQL);
        DB::statement(
            'ALTER TABLE attendance_records ENABLE TRIGGER attendance_records_preserve_event_evidence_trigger',
        );

        DB::statement(<<<'SQL'
            ALTER TABLE attendance_sync_receipts
                ADD COLUMN sequence bigserial,
                ADD COLUMN server_event_id uuid NOT NULL DEFAULT gen_random_uuid(),
                ADD COLUMN business_membership_id uuid NULL,
                ADD COLUMN business_location_id uuid NULL,
                ADD COLUMN timezone_at_event varchar(64) NULL,
                ADD COLUMN work_date date NULL,
                ADD COLUMN reported_at timestamptz NULL,
                ADD COLUMN source varchar(20) NULL,
                ADD COLUMN server_attendance_id_at_accept uuid NULL,
                ALTER COLUMN attendance_record_id DROP NOT NULL
            SQL);

        DB::statement(<<<'SQL'
            UPDATE attendance_sync_receipts receipt
            SET
                business_membership_id = record.business_membership_id,
                business_location_id = record.business_location_id,
                timezone_at_event = record.timezone_at_event,
                work_date = record.work_date,
                reported_at = CASE receipt.operation
                    WHEN 'check_in' THEN record.check_in_reported_at
                    ELSE record.check_out_reported_at
                END,
                source = CASE receipt.operation
                    WHEN 'check_in' THEN record.check_in_source
                    ELSE record.check_out_source
                END,
                server_attendance_id_at_accept = receipt.attendance_record_id
            FROM attendance_records record
            WHERE record.id = receipt.attendance_record_id
            SQL);

        $incomplete = DB::table('attendance_sync_receipts')
            ->where(function ($query): void {
                $query->whereNull('business_membership_id')
                    ->orWhereNull('business_location_id')
                    ->orWhereNull('timezone_at_event')
                    ->orWhereNull('work_date')
                    ->orWhereNull('reported_at')
                    ->orWhereNull('source')
                    ->orWhereNull('attendance_record_id');
            })
            ->exists();

        if ($incomplete) {
            throw new RuntimeException(
                'Attendance receipt backfill is incomplete; migration aborted.',
            );
        }

        DB::statement(<<<'SQL'
            ALTER TABLE attendance_sync_receipts
                ALTER COLUMN business_membership_id SET NOT NULL,
                ALTER COLUMN business_location_id SET NOT NULL,
                ALTER COLUMN timezone_at_event SET NOT NULL,
                ALTER COLUMN work_date SET NOT NULL,
                ALTER COLUMN reported_at SET NOT NULL,
                ALTER COLUMN source SET NOT NULL,
                ADD CONSTRAINT attendance_sync_receipts_event_id_unique
                    UNIQUE (server_event_id),
                ADD CONSTRAINT attendance_sync_receipts_sequence_unique
                    UNIQUE (sequence),
                ADD CONSTRAINT attendance_sync_receipts_membership_fk
                    FOREIGN KEY (business_membership_id)
                    REFERENCES business_memberships(id) ON DELETE RESTRICT,
                ADD CONSTRAINT attendance_sync_receipts_location_fk
                    FOREIGN KEY (business_location_id)
                    REFERENCES business_locations(id) ON DELETE RESTRICT,
                ADD CONSTRAINT attendance_sync_receipts_event_scope_check
                    CHECK (
                        char_length(btrim(timezone_at_event)) BETWEEN 1 AND 64
                        AND source IN ('kiosk')
                    )
            SQL);

        DB::statement(<<<'SQL'
            CREATE INDEX attendance_sync_receipts_business_sequence_index
            ON attendance_sync_receipts (business_id, sequence)
            SQL);
    }

    public function down(): void
    {
        if (DB::getDriverName() !== 'pgsql') {
            throw new RuntimeException('PostgreSQL required.');
        }

        if (DB::table('attendance_sync_receipts')
            ->whereNull('attendance_record_id')
            ->exists()) {
            throw new RuntimeException(
                'Rollback refused: orphan attendance events exist.',
            );
        }

        DB::statement(
            'DROP INDEX attendance_sync_receipts_business_sequence_index',
        );
        DB::statement(<<<'SQL'
            ALTER TABLE attendance_sync_receipts
                DROP CONSTRAINT attendance_sync_receipts_event_scope_check,
                DROP CONSTRAINT attendance_sync_receipts_location_fk,
                DROP CONSTRAINT attendance_sync_receipts_membership_fk,
                DROP CONSTRAINT attendance_sync_receipts_sequence_unique,
                DROP CONSTRAINT attendance_sync_receipts_event_id_unique,
                ALTER COLUMN attendance_record_id SET NOT NULL,
                DROP COLUMN server_attendance_id_at_accept,
                DROP COLUMN source,
                DROP COLUMN reported_at,
                DROP COLUMN work_date,
                DROP COLUMN timezone_at_event,
                DROP COLUMN business_location_id,
                DROP COLUMN business_membership_id,
                DROP COLUMN server_event_id,
                DROP COLUMN sequence
            SQL);
    }
};
