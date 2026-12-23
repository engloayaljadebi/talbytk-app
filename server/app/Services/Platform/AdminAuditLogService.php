<?php

declare(strict_types=1);

namespace App\Services\Platform;

use App\Http\Middleware\AssignRequestId;
use App\Models\AuditLog;
use App\Models\User;
use Illuminate\Support\Facades\Config;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Str;
use Throwable;

/**
 * Centralized append-only audit logger with strict allowlist filtering.
 *
 * - Succeeded mutations call record() inside the same DB transaction (atomic).
 * - Denied/failed attempts call recordOutsideTransaction() using an independent
 *   PostgreSQL connection when an outer transaction is active, so rollbacks
 *   cannot erase security audit records.
 * - Falls back to structured application log only if database storage fails.
 */
final class AdminAuditLogService
{
    public const INDEPENDENT_CONNECTION = 'pgsql_audit';

    /** @var list<string> */
    private const FORBIDDEN_KEYS = [
        'password',
        'password_confirmation',
        'remember_token',
        'attendance_pin',
        'attendance_pin_hash',
        'token',
        'secret',
        'api_key',
        'identity_document_number',
        'identity_document_front',
        'identity_document_back',
    ];

    /**
     * @param  array<string, mixed>|null  $changes
     * @param  list<string>  $allowedKeys
     */
    public function record(
        ?User $actor,
        string $action,
        string $targetType,
        ?string $targetId,
        string $outcome,
        ?string $reason = null,
        ?array $changes = null,
        array $allowedKeys = [],
        ?string $businessId = null,
        string $actorType = 'platform_admin',
    ): AuditLog {
        return AuditLog::query()->create(
            $this->buildPayload(
                $actor,
                $action,
                $targetType,
                $targetId,
                $outcome,
                $reason,
                $changes,
                $allowedKeys,
                $businessId,
                $actorType,
            ),
        );
    }

    /**
     * Records denied/failed attempts outside any active transaction using a
     * dedicated PostgreSQL connection so outer rollbacks cannot discard them.
     * Falls back to structured logging if PostgreSQL itself fails.
     *
     * @param  array<string, mixed>|null  $changes
     * @param  list<string>  $allowedKeys
     */
    public function recordOutsideTransaction(
        ?User $actor,
        string $action,
        string $targetType,
        ?string $targetId,
        string $outcome,
        ?string $reason = null,
        ?array $changes = null,
        array $allowedKeys = [],
        ?string $businessId = null,
        string $actorType = 'platform_admin',
    ): void {
        $payload = $this->buildPayload(
            $actor,
            $action,
            $targetType,
            $targetId,
            $outcome,
            $reason,
            $changes,
            $allowedKeys,
            $businessId,
            $actorType,
        );

        try {
            if (DB::transactionLevel() > 0 && $this->configureIndependentConnection()) {
                $payload['id'] = (string) Str::uuid7();
                $payload['changes'] = $payload['changes'] !== null
                    ? json_encode($payload['changes'], JSON_THROW_ON_ERROR)
                    : null;

                DB::connection(self::INDEPENDENT_CONNECTION)
                    ->table('audit_logs')
                    ->insert($payload);

                return;
            }

            AuditLog::query()->create($payload);
        } catch (Throwable $exception) {
            Log::error('audit_fallback', [
                'actor_user_id' => $actor?->getKey(),
                'actor_type' => $actorType,
                'business_id' => $businessId,
                'action' => $action,
                'target_type' => $targetType,
                'target_id' => $targetId,
                'outcome' => $outcome,
                'reason' => $reason,
                'audit_error' => $exception::class,
            ]);
        }
    }

    /**
     * Filters before/after arrays strictly to the explicit allowlist while
     * unconditionally dropping forbidden sensitive keys.
     *
     * @param  array<string, mixed>  $changes
     * @param  list<string>  $allowedKeys
     * @return array<string, mixed>
     */
    public function filterChanges(array $changes, array $allowedKeys): array
    {
        if ($allowedKeys === []) {
            return [];
        }

        $safeKeys = array_values(array_diff($allowedKeys, self::FORBIDDEN_KEYS));
        $result = [];

        foreach (['before', 'after'] as $branch) {
            if (isset($changes[$branch]) && is_array($changes[$branch])) {
                $result[$branch] = array_intersect_key(
                    $changes[$branch],
                    array_flip($safeKeys),
                );
            }
        }

        if ($result !== []) {
            return $result;
        }

        return array_intersect_key($changes, array_flip($safeKeys));
    }

    /**
     * @param  array<string, mixed>|null  $changes
     * @param  list<string>  $allowedKeys
     * @return array<string, mixed>
     */
    private function buildPayload(
        ?User $actor,
        string $action,
        string $targetType,
        ?string $targetId,
        string $outcome,
        ?string $reason,
        ?array $changes,
        array $allowedKeys,
        ?string $businessId,
        string $actorType,
    ): array {
        $filtered = $changes !== null
            ? $this->filterChanges($changes, $allowedKeys)
            : null;

        $request = app()->bound('request') ? request() : null;

        return [
            'actor_user_id' => $actor?->getKey(),
            'actor_type' => $actorType,
            'acting_on_behalf_of_business_id' => $businessId,
            'action' => $action,
            'target_type' => $targetType,
            'target_id' => $targetId,
            'outcome' => $outcome,
            'reason' => $reason !== null && trim($reason) !== '' ? trim($reason) : null,
            'changes' => $filtered,
            'request_id' => $request?->attributes->get(AssignRequestId::ATTRIBUTE_NAME),
            'ip_address' => $request?->ip(),
            'user_agent' => $request?->userAgent(),
            'created_at' => now(),
        ];
    }

    private function configureIndependentConnection(): bool
    {
        $defaultName = (string) Config::get('database.default', 'pgsql');
        $defaultConfig = Config::get("database.connections.{$defaultName}");

        if (! is_array($defaultConfig) || ($defaultConfig['driver'] ?? null) !== 'pgsql') {
            return false;
        }

        Config::set('database.connections.'.self::INDEPENDENT_CONNECTION, $defaultConfig);

        return true;
    }
}
