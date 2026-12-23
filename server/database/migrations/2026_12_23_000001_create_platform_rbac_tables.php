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
        Schema::create('platform_roles', function (Blueprint $table): void {
            $table->string('code', 50)->primary();
            $table->string('name_ar', 120);
            $table->text('description')->nullable();
            $table->boolean('is_system')->default(false);
            $table->boolean('is_active')->default(true);
            $table->timestampsTz();
        });

        Schema::create('platform_permissions', function (Blueprint $table): void {
            $table->string('code', 80)->primary();
            $table->string('group_code', 50);
            $table->string('name_ar', 160);
            $table->boolean('is_sensitive')->default(false);
            $table->timestampsTz();

            $table->index('group_code');
        });

        Schema::create('platform_role_permissions', function (Blueprint $table): void {
            $table->string('role_code', 50);
            $table->string('permission_code', 80);
            $table->timestampTz('created_at')->useCurrent();

            $table->primary(['role_code', 'permission_code'], 'platform_role_permissions_primary');

            $table->foreign('role_code')
                ->references('code')
                ->on('platform_roles')
                ->cascadeOnUpdate()
                ->cascadeOnDelete();

            $table->foreign('permission_code')
                ->references('code')
                ->on('platform_permissions')
                ->cascadeOnUpdate()
                ->cascadeOnDelete();

            $table->index('permission_code');
        });

        Schema::create('platform_permission_grants', function (Blueprint $table): void {
            $table->uuid('id')->primary();
            $table->uuid('user_id');
            $table->string('permission_code', 80);
            $table->uuid('granted_by_user_id')->nullable();
            $table->timestampTz('granted_at')->useCurrent();
            $table->text('grant_reason')->nullable();
            $table->uuid('revoked_by_user_id')->nullable();
            $table->timestampTz('revoked_at')->nullable();
            $table->text('revoke_reason')->nullable();

            $table->foreign('user_id')
                ->references('id')
                ->on('users')
                ->restrictOnDelete();

            $table->foreign('permission_code')
                ->references('code')
                ->on('platform_permissions')
                ->cascadeOnUpdate()
                ->restrictOnDelete();

            $table->foreign('granted_by_user_id')
                ->references('id')
                ->on('users')
                ->restrictOnDelete();

            $table->foreign('revoked_by_user_id')
                ->references('id')
                ->on('users')
                ->restrictOnDelete();

            $table->index(['user_id', 'permission_code']);
            $table->index('permission_code');
        });

        DB::statement('
            ALTER TABLE platform_permission_grants
            ADD CONSTRAINT platform_permission_grants_revoked_date_check
            CHECK (revoked_at IS NULL OR revoked_at >= granted_at)
        ');

        DB::statement('
            ALTER TABLE platform_permission_grants
            ADD CONSTRAINT platform_permission_grants_revoked_consistency_check
            CHECK (
                (revoked_at IS NULL AND revoked_by_user_id IS NULL AND revoke_reason IS NULL)
                OR
                (revoked_at IS NOT NULL AND revoked_by_user_id IS NOT NULL)
            )
        ');

        DB::statement('
            CREATE UNIQUE INDEX platform_permission_grants_active_unique
            ON platform_permission_grants (user_id, permission_code)
            WHERE revoked_at IS NULL
        ');
    }

    public function down(): void
    {
        Schema::dropIfExists('platform_permission_grants');
        Schema::dropIfExists('platform_role_permissions');
        Schema::dropIfExists('platform_permissions');
        Schema::dropIfExists('platform_roles');
    }
};
