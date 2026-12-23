<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        DB::statement('ALTER TABLE verifications DROP CONSTRAINT IF EXISTS verifications_status_check');
        DB::statement("
            ALTER TABLE verifications
            ADD CONSTRAINT verifications_status_check
            CHECK (
                status IN (
                    'pending',
                    'requires_info',
                    'approved',
                    'rejected',
                    'revoked',
                    'expired'
                )
            )
        ");

        DB::statement('DROP INDEX IF EXISTS verifications_business_current_unique');
        DB::statement("
            CREATE UNIQUE INDEX verifications_business_current_unique
            ON verifications (business_id, verification_type_code)
            WHERE business_id IS NOT NULL
              AND status IN ('pending', 'requires_info', 'approved')
        ");

        Schema::create('verification_events', function (Blueprint $table): void {
            $table->uuid('id')->primary();
            $table->uuid('verification_id');
            $table->uuid('actor_user_id')->nullable();
            $table->string('from_status', 20)->nullable();
            $table->string('to_status', 20);
            $table->text('note')->nullable();
            $table->timestampTz('created_at')->useCurrent();

            $table->foreign('verification_id')
                ->references('id')
                ->on('verifications')
                ->cascadeOnDelete();

            $table->foreign('actor_user_id')
                ->references('id')
                ->on('users')
                ->nullOnDelete();

            $table->index(['verification_id', 'created_at']);
        });

        DB::statement("
            ALTER TABLE verification_events
            ADD CONSTRAINT verification_events_to_status_check
            CHECK (
                to_status IN (
                    'pending',
                    'requires_info',
                    'approved',
                    'rejected',
                    'revoked',
                    'expired'
                )
            )
        ");

        DB::statement("
            ALTER TABLE verification_events
            ADD CONSTRAINT verification_events_from_status_check
            CHECK (
                from_status IS NULL
                OR from_status IN (
                    'pending',
                    'requires_info',
                    'approved',
                    'rejected',
                    'revoked',
                    'expired'
                )
            )
        ");

        DB::unprepared(<<<'SQL'
            CREATE OR REPLACE FUNCTION prevent_verification_events_mutation()
            RETURNS trigger
            LANGUAGE plpgsql
            AS $$
            BEGIN
                RAISE EXCEPTION 'verification_events is append-only; UPDATE and DELETE are prohibited';
            END;
            $$;

            CREATE TRIGGER verification_events_prevent_mutation
            BEFORE UPDATE OR DELETE
            ON verification_events
            FOR EACH ROW
            EXECUTE FUNCTION prevent_verification_events_mutation();
        SQL);
    }

    public function down(): void
    {
        DB::unprepared('DROP TRIGGER IF EXISTS verification_events_prevent_mutation ON verification_events');
        Schema::dropIfExists('verification_events');
        DB::unprepared('DROP FUNCTION IF EXISTS prevent_verification_events_mutation()');

        DB::statement('DROP INDEX IF EXISTS verifications_business_current_unique');
        DB::statement("
            CREATE UNIQUE INDEX verifications_business_current_unique
            ON verifications (business_id, verification_type_code)
            WHERE business_id IS NOT NULL
              AND status IN ('pending', 'approved')
        ");

        DB::statement('ALTER TABLE verifications DROP CONSTRAINT IF EXISTS verifications_status_check');
        DB::statement("
            ALTER TABLE verifications
            ADD CONSTRAINT verifications_status_check
            CHECK (
                status IN (
                    'pending',
                    'approved',
                    'rejected',
                    'revoked',
                    'expired'
                )
            )
        ");
    }
};
