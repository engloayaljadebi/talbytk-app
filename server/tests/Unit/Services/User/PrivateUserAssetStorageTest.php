<?php

declare(strict_types=1);

namespace Tests\Unit\Services\User;

use App\Services\User\PrivateUserAssetStorage;
use Illuminate\Support\Facades\Storage;
use Tests\TestCase;

final class PrivateUserAssetStorageTest extends TestCase
{
    public function test_cleanup_ignores_path_traversal_and_deletes_only_safe_paths(): void
    {
        Storage::fake('talbytk_private');
        $disk = Storage::disk('talbytk_private');

        $victimPath = 'users/victim-id/identity-front.enc';
        $safePath = 'users/target-id/profile-photo.jpg';
        $disk->put($victimPath, 'secret');
        $disk->put($safePath, 'photo');

        $storage = new PrivateUserAssetStorage;
        $storage->cleanup([
            'users/target-id/../../users/victim-id/identity-front.enc',
            "users/target-id/profile-photo.jpg\0",
            'users//target-id/profile-photo.jpg',
            '../users/victim-id/identity-front.enc',
        ]);

        $this->assertTrue($disk->exists($victimPath));
        $this->assertTrue($disk->exists($safePath));

        $storage->cleanup([$safePath]);

        $this->assertFalse($disk->exists($safePath));
        $this->assertTrue($disk->exists($victimPath));
    }

    public function test_cleanup_staging_ignores_path_traversal_outside_staging_prefix(): void
    {
        Storage::fake('talbytk_private');
        $disk = Storage::disk('talbytk_private');

        $victimPath = 'users/victim-id/identity-document.enc';
        $safeStaging = 'staging/admin-user-creation/temp-photo.png';
        $disk->put($victimPath, 'secret');
        $disk->put($safeStaging, 'temp');

        $storage = new PrivateUserAssetStorage;
        $storage->cleanupStaging([
            'profile_photo' => 'staging/admin-user-creation/../../users/victim-id/identity-document.enc',
            'business_logo' => 'staging/admin-user-creation/./temp-photo.png',
        ]);

        $this->assertTrue($disk->exists($victimPath));
        $this->assertTrue($disk->exists($safeStaging));

        $storage->cleanupStaging([
            'profile_photo' => $safeStaging,
        ]);

        $this->assertFalse($disk->exists($safeStaging));
        $this->assertTrue($disk->exists($victimPath));
    }
}
