<?php

namespace App\Services\Attendance;

use InvalidArgumentException;
use RuntimeException;
use SensitiveParameter;

/** Cryptographic primitives only; callers must authorize and rate-limit first. */
final class AttendancePinCodec
{
    public const OFFLINE_ITERATIONS = 600000;

    public function __construct(#[SensitiveParameter] private readonly string $pepper)
    {
        if (strlen($pepper) < 32) {
            throw new InvalidArgumentException('Attendance PIN pepper is missing or too short.');
        }
        if (! defined('PASSWORD_ARGON2ID')) {
            throw new RuntimeException('Argon2id is required for attendance PINs.');
        }
    }

    public static function validPin(#[SensitiveParameter] string $pin): bool
    {
        return preg_match('/\A[0-9]{4,8}\z/', $pin) === 1;
    }

    private function input(string $membershipId, #[SensitiveParameter] string $pin): string
    {
        if (! self::validPin($pin) || preg_match('/\A[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}\z/i', $membershipId) !== 1) {
            throw new InvalidArgumentException('Invalid attendance PIN or membership scope.');
        }

        return hash_hmac('sha256', 'talbytk:attendance:pin:v1:'.strtolower($membershipId).':'.$pin, $this->pepper);
    }

    public function hashForServer(string $membershipId, #[SensitiveParameter] string $pin): string
    {
        return password_hash($this->input($membershipId, $pin), PASSWORD_ARGON2ID, [
            'memory_cost' => 19456,
            'time_cost' => 2,
            'threads' => 1,
        ]);
    }

    public function verifyServer(string $membershipId, #[SensitiveParameter] string $pin, #[SensitiveParameter] string $hash): bool
    {
        if (! self::validPin($pin) || password_get_info($hash)['algoName'] !== 'argon2id') {
            return false;
        }

        return password_verify($this->input($membershipId, $pin), $hash);
    }

    /** Raw 32-byte output, compatible with the Dart verifier. */
    public static function deriveOffline(#[SensitiveParameter] string $pin, string $salt): string
    {
        if (! self::validPin($pin) || strlen($salt) < 16 || strlen($salt) > 32) {
            throw new InvalidArgumentException('Invalid offline PIN derivation input.');
        }

        return hash_pbkdf2('sha256', $pin, $salt, self::OFFLINE_ITERATIONS, 32, true);
    }

    /** Call only after authorized online PIN enrollment/verification. */
    public function newOfflineMaterial(#[SensitiveParameter] string $pin): array
    {
        $salt = random_bytes(32);

        return [
            'iterations' => self::OFFLINE_ITERATIONS,
            'salt' => base64_encode($salt),
            'verifier' => base64_encode(self::deriveOffline($pin, $salt)),
        ];
    }
}
