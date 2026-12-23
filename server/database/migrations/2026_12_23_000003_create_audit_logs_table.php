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
        Schema::create('audit_logs', function (Blueprint $table): void {
            $table->uuid('id')->primary();
            $table->uuid('actor_user_id')->nullable();
            $table->string('actor_type', 30)->default('platform_admin');
            $table->uuid('acting_on_behalf_of_business_id')->nullable();
            $table->string('action', 100);
            $table->string('target_type', 100);
            $table->string('target_id', 64)->nullable();
            $table->string('outcome', 20);
            $table->text('reason')->nullable();
            $table->jsonb('changes')->nullable();
            $table->string('request_id', 64)->nullable();
            $table->ipAddress('ip_address')->nullable();
            $table->text('user_agent')->nullable();
            $table->timestampTz('created_at')->useCurrent();

            $table->foreign('actor_user_id')
                ->references('id')
                ->on('users')
                ->nullOnDelete();

            $table->foreign('acting_on_behalf_of_business_id')
                ->references('id')
                ->on('businesses')
                ->nullOnDelete();
        });

        DB::statement("
            ALTER TABLE audit_logs
            ADD CONSTRAINT audit_logs_actor_type_check
            CHECK (actor_type IN ('platform_admin', 'user', 'system'))
        ");

        DB::statement("
            ALTER TABLE audit_logs
            ADD CONSTRAINT audit_logs_outcome_check
            CHECK (outcome IN ('succeeded', 'denied', 'failed'))
        ");

        DB::statement('CREATE INDEX audit_logs_actor_created_idx ON audit_logs (actor_user_id, created_at DESC)');
        DB::statement('CREATE INDEX audit_logs_target_created_idx ON audit_logs (target_type, target_id, created_at DESC)');
        DB::statement('CREATE INDEX audit_logs_business_created_idx ON audit_logs (acting_on_behalf_of_business_id, created_at DESC)');
        DB::statement('CREATE INDEX audit_logs_action_outcome_created_idx ON audit_logs (action, outcome, created_at DESC)');
        DB::statement('CREATE INDEX audit_logs_created_idx ON audit_logs (created_at DESC)');

        DB::unprepared(<<<'SQL'
            CREATE OR REPLACE FUNCTION prevent_audit_logs_mutation()
            RETURNS trigger
            LANGUAGE plpgsql
            AS $$
            BEGIN
                RAISE EXCEPTION 'audit_logs is append-only; UPDATE and DELETE are prohibited';
            END;
            $$;

            CREATE TRIGGER audit_logs_prevent_mutation
            BEFORE UPDATE OR DELETE
            ON audit_logs
            FOR EACH ROW
            EXECUTE FUNCTION prevent_audit_logs_mutation();
        SQL);
    }

    public function down(): void
    {
        DB::unprepared('DROP TRIGGER IF EXISTS audit_logs_prevent_mutation ON audit_logs');
        Schema::dropIfExists('audit_logs');
        DB::unprepared('DROP FUNCTION IF EXISTS prevent_audit_logs_mutation()');
    }
};
