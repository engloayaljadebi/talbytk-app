<?php

namespace Tests\Unit;

use App\Services\Attendance\AttendancePinCodec;
use InvalidArgumentException;
use PHPUnit\Framework\TestCase;

final class AttendancePinCodecTest extends TestCase
{
    private const MEMBER = '00000000-0000-4000-8000-000000000001';

    private const OTHER = '00000000-0000-4000-8000-000000000002';

    private function codec(): AttendancePinCodec
    {
        return new AttendancePinCodec(str_repeat('T', 32)); // Test-only pepper.
    }

    public function test_server_hash_is_argon2id_and_scoped(): void
    {
        $codec = $this->codec();
        $hash = $codec->hashForServer(self::MEMBER, '0123');
        self::assertSame('argon2id', password_get_info($hash)['algoName']);
        self::assertTrue($codec->verifyServer(self::MEMBER, '0123', $hash));
        self::assertFalse($codec->verifyServer(self::MEMBER, '0124', $hash));
        self::assertFalse($codec->verifyServer(self::OTHER, '0123', $hash));
        self::assertFalse((new AttendancePinCodec(str_repeat('X', 32)))->verifyServer(self::MEMBER, '0123', $hash));
        self::assertNotSame($hash, $codec->hashForServer(self::MEMBER, '0123'));
    }

    public function test_offline_derivation_matches_dart_test_vector(): void
    {
        $salt = base64_decode('AAECAwQFBgcICQoLDA0ODw==', true);
        self::assertSame('nznZxxwixMRZvCy6zG104hhBhdZx2R8KNKaDRBOghJ0=', base64_encode(AttendancePinCodec::deriveOffline('1234', $salt)));
    }

    public function test_offline_material_has_independent_random_salts(): void
    {
        $codec = $this->codec();
        $a = $codec->newOfflineMaterial('1234');
        $b = $codec->newOfflineMaterial('1234');
        self::assertSame(['iterations', 'salt', 'verifier'], array_keys($a));
        self::assertSame(600000, $a['iterations']);
        self::assertSame(32, strlen(base64_decode($a['salt'], true)));
        self::assertSame(32, strlen(base64_decode($a['verifier'], true)));
        self::assertNotSame($a['salt'], $b['salt']);
        self::assertNotSame($a['verifier'], $b['verifier']);
        self::assertSame($a['verifier'], base64_encode(AttendancePinCodec::deriveOffline('1234', base64_decode($a['salt'], true))));
    }

    public function test_pin_format_preserves_leading_zero_and_rejects_invalid_values(): void
    {
        foreach (['0000', '12345678'] as $pin) {
            self::assertTrue(AttendancePinCodec::validPin($pin));
        }
        foreach (['123', '123456789', ' 1234', "1234\n", '12a4', ''] as $pin) {
            self::assertFalse(AttendancePinCodec::validPin($pin));
        }
        self::assertFalse($this->codec()->verifyServer(self::MEMBER, '1234', 'bad-hash'));
    }

    public function test_short_pepper_is_rejected(): void
    {
        $this->expectException(InvalidArgumentException::class);
        new AttendancePinCodec('short');
    }

    public function test_short_salt_is_rejected(): void
    {
        $this->expectException(InvalidArgumentException::class);
        AttendancePinCodec::deriveOffline('1234', 'short');
    }
}
