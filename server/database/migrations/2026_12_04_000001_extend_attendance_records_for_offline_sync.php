<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        if (DB::getDriverName() !== 'pgsql') {
            throw new RuntimeException(
                'Attendance migration requires PostgreSQL.'
            );
        }

        DB::statement(<<<'SQL'
            ALTER TABLE attendance_records
                ADD COLUMN timezone_at_event varchar(64) NULL,
                ADD COLUMN requires_review boolean NOT NULL DEFAULT false,
                ADD COLUMN version bigint NOT NULL DEFAULT 1,

                ADD COLUMN check_in_approval_status
                    varchar(20) NOT NULL DEFAULT 'pending',

                ADD COLUMN check_in_approved_by_user_id
                    uuid NULL REFERENCES users(id) ON DELETE RESTRICT,

                ADD COLUMN check_in_approved_at timestamptz NULL,
                ADD COLUMN check_in_approval_reason text NULL,

                ADD COLUMN check_out_approval_status
                    varchar(20) NOT NULL DEFAULT 'pending',

                ADD COLUMN check_out_approved_by_user_id
                    uuid NULL REFERENCES users(id) ON DELETE RESTRICT,

                ADD COLUMN check_out_approved_at timestamptz NULL,
                ADD COLUMN check_out_approval_reason text NULL
            SQL
        );

        DB::statement(<<<'SQL'
            ALTER TABLE attendance_records
                DROP CONSTRAINT attendance_records_punch_check,
                ALTER COLUMN check_in_at DROP NOT NULL
            SQL
        );

        DB::statement(<<<'SQL'
            ALTER TABLE attendance_records
                ADD CONSTRAINT attendance_records_version_check
                CHECK (version >= 1),

                ADD CONSTRAINT attendance_records_timezone_check
                CHECK (
                    timezone_at_event IS NULL
                    OR char_length(btrim(timezone_at_event)) > 0
                ),

                ADD CONSTRAINT attendance_records_punch_check
                CHECK (
                    check_in_source IN (
                        'mobile', 'kiosk', 'manager', 'auto'
                    )
                    AND (
                        check_in_at IS NOT NULL
                        OR (
                            timezone_at_event IS NOT NULL
                            AND check_in_reported_at IS NOT NULL
                            AND check_in_received_at IS NOT NULL
                            AND check_in_time_trusted = false
                            AND (
                                check_in_approval_status = 'rejected'
                                OR (check_in_approval_status = 'pending'
                                    AND requires_review = true)
                            )
                        )
                    )
                    AND (
                        check_out_at IS NULL
                        OR (
                            check_in_at IS NOT NULL
                            AND check_out_at > check_in_at
                        )
                    )
                    AND (
                        check_in_reported_at IS NULL
                        OR check_out_reported_at IS NULL
                        OR check_out_reported_at >
                            check_in_reported_at
                    )
                    AND (
                        (
                            check_out_source IS NULL
                            AND check_out_at IS NULL
                            AND check_out_reported_at IS NULL
                            AND check_out_received_at IS NULL
                            AND check_out_time_trusted = false
                        )
                        OR
                        (
                            check_out_source IS NOT NULL
                            AND check_out_source IN (
                                'mobile', 'kiosk',
                                'manager', 'auto'
                            )
                            AND (
                                check_out_at IS NOT NULL
                                OR (
                                    timezone_at_event IS NOT NULL
                                    AND check_out_reported_at
                                        IS NOT NULL
                                    AND check_out_received_at
                                        IS NOT NULL
                                    AND check_out_time_trusted
                                        = false
                                    AND (
                                        check_out_approval_status = 'rejected'
                                        OR (check_out_approval_status = 'pending'
                                            AND requires_review = true)
                                    )
                                )
                            )
                        )
                    )
                )
            SQL
        );

        foreach (['check_in', 'check_out'] as $prefix) {
            DB::statement("
                ALTER TABLE attendance_records
                ADD CONSTRAINT attendance_records_{$prefix}_approval_check
                CHECK (
                    (
                        {$prefix}_approval_status = 'pending'
                        AND {$prefix}_approved_by_user_id IS NULL
                        AND {$prefix}_approved_at IS NULL
                        AND {$prefix}_approval_reason IS NULL
                    )
                    OR
                    (
                        {$prefix}_approval_status = 'approved'
                        AND {$prefix}_approved_by_user_id IS NOT NULL
                        AND {$prefix}_approved_at IS NOT NULL
                        AND {$prefix}_at IS NOT NULL
                        AND {$prefix}_source IS NOT NULL
                    )
                    OR
                    (
                        {$prefix}_approval_status = 'rejected'
                        AND {$prefix}_approved_by_user_id IS NOT NULL
                        AND {$prefix}_approved_at IS NOT NULL
                        AND {$prefix}_approval_reason IS NOT NULL
                        AND char_length(
                            btrim({$prefix}_approval_reason)
                        ) > 0
                        AND {$prefix}_at IS NULL
                        AND {$prefix}_reported_at IS NOT NULL
                        AND {$prefix}_source IS NOT NULL
                        AND {$prefix}_time_trusted = false
                    )
                )
            ");
        }

        // Original event evidence is append-once, not an editable official time.
        DB::statement(<<<'SQL'
            CREATE OR REPLACE FUNCTION attendance_records_preserve_event_evidence()
            RETURNS trigger LANGUAGE plpgsql AS $$
            BEGIN
                IF NEW.id IS DISTINCT FROM OLD.id
                    OR NEW.business_membership_id IS DISTINCT FROM OLD.business_membership_id
                    OR NEW.business_location_id IS DISTINCT FROM OLD.business_location_id
                    OR NEW.work_date IS DISTINCT FROM OLD.work_date
                    OR NEW.check_in_source IS DISTINCT FROM OLD.check_in_source
                    OR NEW.check_in_time_trusted IS DISTINCT FROM OLD.check_in_time_trusted
                    OR (OLD.timezone_at_event IS NOT NULL AND NEW.timezone_at_event IS DISTINCT FROM OLD.timezone_at_event)
                    OR (OLD.check_in_reported_at IS NOT NULL AND NEW.check_in_reported_at IS DISTINCT FROM OLD.check_in_reported_at)
                    OR (OLD.check_in_received_at IS NOT NULL AND NEW.check_in_received_at IS DISTINCT FROM OLD.check_in_received_at)
                    OR (OLD.check_out_reported_at IS NOT NULL AND NEW.check_out_reported_at IS DISTINCT FROM OLD.check_out_reported_at)
                    OR (OLD.check_out_received_at IS NOT NULL AND NEW.check_out_received_at IS DISTINCT FROM OLD.check_out_received_at)
                    OR (OLD.check_out_source IS NOT NULL AND NEW.check_out_source IS DISTINCT FROM OLD.check_out_source)
                    OR (OLD.check_out_source IS NOT NULL AND NEW.check_out_time_trusted IS DISTINCT FROM OLD.check_out_time_trusted)
                THEN
                    RAISE EXCEPTION USING ERRCODE = '23514',
                        MESSAGE = 'Original attendance event evidence is immutable';
                END IF;
                RETURN NEW;
            END;
            $$
            SQL
        );

        DB::statement(<<<'SQL'
            CREATE TRIGGER attendance_records_preserve_event_evidence_trigger
            BEFORE UPDATE ON attendance_records
            FOR EACH ROW EXECUTE FUNCTION attendance_records_preserve_event_evidence()
            SQL
        );

        DB::statement(<<<'SQL'
            CREATE INDEX attendance_records_review_queue_index
            ON attendance_records (
                business_location_id,
                work_date
            )
            WHERE requires_review = true
            SQL
        );
    }

    public function down(): void
    {
        if (DB::getDriverName() !== 'pgsql') {
            throw new RuntimeException(
                'Attendance migration requires PostgreSQL.'
            );
        }

        DB::statement(
            'LOCK TABLE attendance_records IN ACCESS EXCLUSIVE MODE'
        );

        $wouldLoseData = DB::table('attendance_records')
            ->where(function ($query): void {
                $query
                    ->whereNull('check_in_at')
                    ->orWhereNotNull('timezone_at_event')
                    ->orWhere('requires_review', true)
                    ->orWhere('version', '<>', 1)
                    ->orWhere('check_in_approval_status', '<>', 'pending')
                    ->orWhere('check_out_approval_status', '<>', 'pending');
            })
            ->exists();

        if ($wouldLoseData) {
            throw new RuntimeException(
                'Rollback refused: offline attendance or approval data exists.'
            );
        }

        DB::statement('DROP TRIGGER attendance_records_preserve_event_evidence_trigger ON attendance_records');
        DB::statement('DROP FUNCTION attendance_records_preserve_event_evidence()');

        DB::statement(<<<'SQL'
            DROP INDEX attendance_records_review_queue_index
            SQL
        );

        DB::statement(<<<'SQL'
            ALTER TABLE attendance_records
                DROP CONSTRAINT attendance_records_punch_check,
                DROP CONSTRAINT attendance_records_version_check,
                DROP CONSTRAINT attendance_records_timezone_check,
                DROP CONSTRAINT attendance_records_check_in_approval_check,
                DROP CONSTRAINT attendance_records_check_out_approval_check,
                ALTER COLUMN check_in_at SET NOT NULL
            SQL
        );

        DB::statement(<<<'SQL'
            ALTER TABLE attendance_records
                ADD CONSTRAINT attendance_records_punch_check
                CHECK (
                    check_in_at IS NOT NULL
                    AND check_in_source IN (
                        'mobile', 'kiosk', 'manager', 'auto'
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
                                'mobile', 'kiosk',
                                'manager', 'auto'
                            )
                            AND check_out_at > check_in_at
                        )
                    )
                )
            SQL
        );

        DB::statement(<<<'SQL'
            ALTER TABLE attendance_records
                DROP COLUMN timezone_at_event,
                DROP COLUMN requires_review,
                DROP COLUMN version,
                DROP COLUMN check_in_approval_status,
                DROP COLUMN check_in_approved_by_user_id,
                DROP COLUMN check_in_approved_at,
                DROP COLUMN check_in_approval_reason,
                DROP COLUMN check_out_approval_status,
                DROP COLUMN check_out_approved_by_user_id,
                DROP COLUMN check_out_approved_at,
                DROP COLUMN check_out_approval_reason
            SQL
        );
    }
};
