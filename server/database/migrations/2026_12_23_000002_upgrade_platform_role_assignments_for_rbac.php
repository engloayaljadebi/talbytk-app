<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Str;

return new class extends Migration
{
    public function up(): void
    {
        $now = now();

        // Ensure core roles exist before adding the FK on platform_role_assignments.
        foreach ([
            [
                'code' => 'platform_super_admin',
                'name_ar' => 'مدير المنصة الأعلى',
                'description' => 'صلاحيات كاملة لإدارة المنصة والأدوار والتدقيق والوثائق الخاصة.',
                'is_system' => true,
                'is_active' => true,
            ],
            [
                'code' => 'platform_admin',
                'name_ar' => 'مدير منصة',
                'description' => 'الإدارة اليومية للمستخدمين والأنشطة والمنتجات والطلبات والاعتمادات.',
                'is_system' => true,
                'is_active' => true,
            ],
            [
                'code' => 'platform_supervisor',
                'name_ar' => 'مشرف منصة',
                'description' => 'مراجعة ومتابعة تشغيلية وفق الصلاحيات المسندة.',
                'is_system' => true,
                'is_active' => true,
            ],
        ] as $role) {
            DB::table('platform_roles')->insertOrIgnore([
                'code' => $role['code'],
                'name_ar' => $role['name_ar'],
                'description' => $role['description'],
                'is_system' => $role['is_system'],
                'is_active' => $role['is_active'],
                'created_at' => $now,
                'updated_at' => $now,
            ]);
        }

        // Backfill surrogate id and lifecycle audit columns.
        Schema::table('platform_role_assignments', function (Blueprint $table): void {
            $table->uuid('id')->nullable();
            $table->text('grant_reason')->nullable();
            $table->uuid('revoked_by_user_id')->nullable();
            $table->text('revoke_reason')->nullable();
        });

        $existing = DB::table('platform_role_assignments')->get(['user_id', 'role_code']);

        foreach ($existing as $row) {
            DB::table('platform_role_assignments')
                ->where('user_id', $row->user_id)
                ->where('role_code', $row->role_code)
                ->whereNull('id')
                ->update(['id' => (string) Str::uuid7()]);
        }

        DB::statement('ALTER TABLE platform_role_assignments ALTER COLUMN id SET DEFAULT gen_random_uuid()');
        DB::statement('ALTER TABLE platform_role_assignments ALTER COLUMN id SET NOT NULL');
        DB::unprepared(<<<'SQL'
            DO $$
            DECLARE
                pk_name text;
            BEGIN
                SELECT conname INTO pk_name
                FROM pg_constraint
                WHERE conrelid = 'platform_role_assignments'::regclass
                  AND contype = 'p'
                LIMIT 1;

                IF pk_name IS NOT NULL THEN
                    EXECUTE format('ALTER TABLE platform_role_assignments DROP CONSTRAINT %I', pk_name);
                END IF;
            END $$;
        SQL);
        DB::statement('ALTER TABLE platform_role_assignments DROP CONSTRAINT IF EXISTS platform_role_assignments_allowed_role_check');

        Schema::table('platform_role_assignments', function (Blueprint $table): void {
            $table->primary('id', 'platform_role_assignments_pkey');

            $table->foreign('role_code')
                ->references('code')
                ->on('platform_roles')
                ->cascadeOnUpdate()
                ->restrictOnDelete();

            $table->foreign('revoked_by_user_id')
                ->references('id')
                ->on('users')
                ->restrictOnDelete();
        });

        DB::statement('
            ALTER TABLE platform_role_assignments
            ADD CONSTRAINT platform_role_assignments_revoked_consistency_check
            CHECK (
                (revoked_at IS NULL AND revoked_by_user_id IS NULL AND revoke_reason IS NULL)
                OR
                (revoked_at IS NOT NULL)
            )
        ');

        DB::statement('
            CREATE UNIQUE INDEX platform_role_assignments_active_unique
            ON platform_role_assignments (user_id, role_code)
            WHERE revoked_at IS NULL
        ');
    }

    public function down(): void
    {
        DB::statement('DROP INDEX IF EXISTS platform_role_assignments_active_unique');
        DB::statement('ALTER TABLE platform_role_assignments DROP CONSTRAINT IF EXISTS platform_role_assignments_revoked_consistency_check');

        Schema::table('platform_role_assignments', function (Blueprint $table): void {
            $table->dropForeign(['role_code']);
            $table->dropForeign(['revoked_by_user_id']);
            $table->dropPrimary('platform_role_assignments_pkey');
            $table->dropColumn(['id', 'grant_reason', 'revoked_by_user_id', 'revoke_reason']);
        });

        DB::statement('
            ALTER TABLE platform_role_assignments
            ADD CONSTRAINT platform_role_assignments_primary PRIMARY KEY (user_id, role_code)
        ');

        DB::statement("
            ALTER TABLE platform_role_assignments
            ADD CONSTRAINT platform_role_assignments_allowed_role_check
            CHECK (role_code = 'platform_admin')
        ");
    }
};
