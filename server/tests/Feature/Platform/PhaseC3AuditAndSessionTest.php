<?php

declare(strict_types=1);

namespace Tests\Feature\Platform;

use App\Models\AuditLog;
use App\Models\PlatformRoleAssignment;
use App\Models\User;
use App\Services\Platform\AdminPasswordResetService;
use Database\Seeders\PlatformRbacSeeder;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Config;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use RuntimeException;
use Tests\TestCase;

/**
 * Isolated PostgreSQL tests for C3-E WITHOUT RefreshDatabase so real
 * `recordOutsideTransaction()` audit logs and custom DB session connections
 * can be verified end-to-end.
 */
final class PhaseC3AuditAndSessionTest extends TestCase
{
    public function test_custom_session_connection_and_table_deletes_only_target_user_sessions(): void
    {
        $this->seed(PlatformRbacSeeder::class);

        $customConnection = 'pgsql_c3_sessions';
        $customTable = 'c3_custom_sessions';
        $baseConfig = Config::get('database.connections.pgsql');
        Config::set("database.connections.{$customConnection}", $baseConfig);

        $admin = $this->makeRoleUser('platform_admin');
        $target = User::factory()->create(['status' => 'active']);
        $other = User::factory()->create(['status' => 'active']);
        $defaultTableExists = Schema::hasTable('sessions');

        try {
            Schema::connection($customConnection)->dropIfExists($customTable);
            Schema::connection($customConnection)->create($customTable, function (Blueprint $table): void {
                $table->string('id')->primary();
                $table->uuid('user_id')->nullable()->index();
                $table->text('payload');
                $table->integer('last_activity');
            });

            DB::connection($customConnection)->table($customTable)->insert([
                ['id' => 'c3-target-sess', 'user_id' => $target->id, 'payload' => 't', 'last_activity' => time()],
                ['id' => 'c3-other-sess', 'user_id' => $other->id, 'payload' => 'o', 'last_activity' => time()],
            ]);

            if ($defaultTableExists) {
                DB::table('sessions')->insert([
                    'id' => 'c3-default-decoy',
                    'user_id' => $target->id,
                    'ip_address' => '127.0.0.1',
                    'user_agent' => 'PHPUnit',
                    'payload' => 'decoy',
                    'last_activity' => time(),
                ]);
            }

            Config::set('session.driver', 'database');
            Config::set('session.connection', $customConnection);
            Config::set('session.table', $customTable);

            app(AdminPasswordResetService::class)->rotate(
                $admin,
                $target,
                'CustomConnPass#2026',
                'Custom session store test',
            );

            // Target session in custom table deleted; other user session preserved.
            $this->assertFalse(
                DB::connection($customConnection)->table($customTable)->where('id', 'c3-target-sess')->exists(),
            );
            $this->assertTrue(
                DB::connection($customConnection)->table($customTable)->where('id', 'c3-other-sess')->exists(),
            );

            // Default sessions table was NOT touched.
            if ($defaultTableExists) {
                $this->assertTrue(
                    DB::table('sessions')->where('id', 'c3-default-decoy')->exists(),
                );
            }

            $audit = DB::table('audit_logs')
                ->where('action', 'user.password_rotated')
                ->where('actor_user_id', $admin->id)
                ->where('target_id', $target->id)
                ->where('outcome', 'succeeded')
                ->latest('created_at')
                ->first();

            $this->assertNotNull($audit);
            $decoded = json_decode((string) $audit->changes, true, 512, JSON_THROW_ON_ERROR);
            $this->assertSame(1, $decoded['after']['deleted_sessions'] ?? null);
            $this->assertSame('database_deleted', $decoded['after']['session_revocation'] ?? null);
        } finally {
            Schema::connection($customConnection)->dropIfExists($customTable);
            if ($defaultTableExists) {
                DB::table('sessions')->where('id', 'c3-default-decoy')->delete();
            }
            DB::table('platform_role_assignments')->where('user_id', $admin->id)->delete();
            User::query()->whereIn('id', [$admin->id, $target->id, $other->id])->delete();
        }
    }

    public function test_denied_and_failed_audit_logs_never_leak_password_or_hash(): void
    {
        $this->seed(PlatformRbacSeeder::class);

        $superAdmin = $this->makeRoleUser('platform_super_admin');
        $admin = $this->makeRoleUser('platform_admin');
        $target = User::factory()->create([
            'status' => 'active',
            'password' => 'OriginalSecret#2026',
        ]);
        $originalHash = (string) $target->password;
        $secretNewPassword = 'UltraSecretNewPassword#2026';

        try {
            $service = app(AdminPasswordResetService::class);

            // 1) Denied path: platform_admin trying to rotate super_admin password.
            try {
                $service->rotate($admin, $superAdmin, $secretNewPassword, 'Denied leak test');
                $this->fail('Expected AuthorizationException was not thrown.');
            } catch (AuthorizationException) {
                // Expected.
            }

            $deniedAudit = DB::table('audit_logs')
                ->where('action', 'user.password_rotated')
                ->where('actor_user_id', $admin->id)
                ->where('target_id', $superAdmin->id)
                ->where('outcome', 'denied')
                ->latest('created_at')
                ->first();

            $this->assertNotNull($deniedAudit);
            $deniedBlob = (string) $deniedAudit->reason.' '.(string) $deniedAudit->changes;
            $this->assertStringNotContainsString($secretNewPassword, $deniedBlob);
            $this->assertStringNotContainsString((string) $superAdmin->password, $deniedBlob);

            // 2) Failed path: force the FIRST AuditLog::creating inside the transaction to fail
            // while allowing recordOutsideTransaction() to persist the real `failed` row.
            $firstFailure = true;
            AuditLog::creating(static function () use (&$firstFailure): bool {
                if ($firstFailure) {
                    $firstFailure = false;
                    throw new RuntimeException('Simulated outage with secret payload');
                }

                return true;
            });

            try {
                $service->rotate($admin, $target, $secretNewPassword, 'Failed leak test');
                $this->fail('Expected RuntimeException was not thrown.');
            } catch (RuntimeException) {
                // Expected.
            } finally {
                AuditLog::flushEventListeners();
            }

            $failedAudit = DB::table('audit_logs')
                ->where('action', 'user.password_rotated')
                ->where('actor_user_id', $admin->id)
                ->where('target_id', $target->id)
                ->where('outcome', 'failed')
                ->latest('created_at')
                ->first();

            $this->assertNotNull($failedAudit);
            $failedBlob = (string) $failedAudit->reason.' '.(string) $failedAudit->changes;
            $this->assertSame('Password rotation failed.', $failedAudit->reason);
            $this->assertStringNotContainsString($secretNewPassword, $failedBlob);
            $this->assertStringNotContainsString('OriginalSecret#2026', $failedBlob);
            $this->assertStringNotContainsString($originalHash, $failedBlob);
        } finally {
            AuditLog::flushEventListeners();
            DB::table('platform_role_assignments')->whereIn('user_id', [$superAdmin->id, $admin->id])->delete();
            User::query()->whereIn('id', [$superAdmin->id, $admin->id, $target->id])->delete();
        }
    }

    private function makeRoleUser(string $roleCode): User
    {
        $user = User::factory()->create(['status' => 'active']);

        PlatformRoleAssignment::query()->create([
            'user_id' => $user->id,
            'role_code' => $roleCode,
            'granted_at' => now()->subMinute(),
        ]);

        return $user;
    }
}
