<?php

declare(strict_types=1);

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Business;
use App\Models\User;
use App\Services\Platform\AdminAuditLogService;
use App\Services\User\PrivateUserAssetStorage;
use Illuminate\Contracts\Encryption\DecryptException;
use Illuminate\Http\Request;
use Illuminate\Http\Response;
use Illuminate\Support\Facades\Gate;
use Illuminate\Support\Facades\Storage;
use Symfony\Component\HttpFoundation\StreamedResponse;
use Throwable;

/**
 * Streams encrypted or private user/business assets exclusively to authorized
 * platform administrators. Records audit BEFORE decrypting or streaming bytes
 * (fail-closed: returns 503 if audit logging fails).
 */
final class PrivateDocumentController extends Controller
{
    /** @var list<string> */
    private const ALLOWED_MIME_TYPES = [
        'image/jpeg',
        'image/png',
        'image/webp',
    ];

    public function userAsset(
        Request $request,
        User $user,
        string $asset,
        PrivateUserAssetStorage $storage,
        AdminAuditLogService $audit,
    ): Response|StreamedResponse {
        $admin = $request->user();
        abort_unless($admin instanceof User, 403);
        Gate::forUser($admin)->authorize('viewPrivateDocuments');

        $expectedPrefix = "users/{$user->id}/";

        return match ($asset) {
            'profile-photo' => $this->auditThenStreamPrivateFile(
                $storage->profilePhotoPath($user),
                $expectedPrefix,
                fn () => $this->recordDocumentAccess($audit, $admin, User::class, (string) $user->id, $asset),
            ),
            'identity-front' => $this->auditThenStreamDecryptedImage(
                "users/{$user->id}/identity-front.enc",
                fn (): ?string => $storage->readIdentityDocumentImage($user, 'front'),
                fn () => $this->recordDocumentAccess($audit, $admin, User::class, (string) $user->id, $asset),
            ),
            'identity-back' => $this->auditThenStreamDecryptedImage(
                "users/{$user->id}/identity-back.enc",
                fn (): ?string => $storage->readIdentityDocumentImage($user, 'back'),
                fn () => $this->recordDocumentAccess($audit, $admin, User::class, (string) $user->id, $asset),
            ),
            default => abort(404),
        };
    }

    public function businessLogo(
        Request $request,
        Business $business,
        PrivateUserAssetStorage $storage,
        AdminAuditLogService $audit,
    ): StreamedResponse {
        $admin = $request->user();
        abort_unless($admin instanceof User, 403);
        Gate::forUser($admin)->authorize('viewPrivateDocuments');

        return $this->auditThenStreamPrivateFile(
            $storage->businessLogoPath($business),
            "businesses/{$business->id}/",
            fn () => $this->recordDocumentAccess($audit, $admin, Business::class, (string) $business->id, 'business-logo', (string) $business->id),
        );
    }

    /** @param callable(): void $recordAudit */
    private function auditThenStreamPrivateFile(?string $path, string $expectedPrefix, callable $recordAudit): StreamedResponse
    {
        abort_if($path === null, 404);

        $normalized = str_replace('\\', '/', ltrim($path, '/'));
        abort_unless(
            str_starts_with($normalized, $expectedPrefix)
            && ! str_contains($normalized, '..'),
            403,
        );

        $disk = Storage::disk('talbytk_private');
        abort_unless($disk->exists($normalized), 404);

        $mimeType = $disk->mimeType($normalized) ?: 'application/octet-stream';
        abort_unless(in_array($mimeType, self::ALLOWED_MIME_TYPES, true), 415);

        // Fail-closed: audit must succeed before opening any read stream.
        $recordAudit();

        return response()->stream(static function () use ($disk, $normalized): void {
            $stream = $disk->readStream($normalized);
            if (is_resource($stream)) {
                fpassthru($stream);
                fclose($stream);
            }
        }, 200, $this->secureHeaders($mimeType));
    }

    /**
     * @param  callable(): ?string  $reader
     * @param  callable(): void  $recordAudit
     */
    private function auditThenStreamDecryptedImage(string $expectedPath, callable $reader, callable $recordAudit): Response
    {
        $disk = Storage::disk('talbytk_private');
        abort_unless($disk->exists($expectedPath), 404);

        // Fail-closed: audit must succeed BEFORE decrypting document bytes.
        $recordAudit();

        try {
            $contents = $reader();
        } catch (DecryptException) {
            abort(404);
        }

        abort_if($contents === null, 404);

        $finfo = new \finfo(FILEINFO_MIME_TYPE);
        $mimeType = $finfo->buffer($contents) ?: 'application/octet-stream';
        abort_unless(in_array($mimeType, self::ALLOWED_MIME_TYPES, true), 415);

        return response($contents, 200, $this->secureHeaders($mimeType));
    }

    private function recordDocumentAccess(
        AdminAuditLogService $audit,
        User $admin,
        string $targetType,
        string $targetId,
        string $documentType,
        ?string $businessId = null,
    ): void {
        try {
            $audit->record(
                actor: $admin,
                action: 'private_document.viewed',
                targetType: $targetType,
                targetId: $targetId,
                outcome: 'succeeded',
                changes: ['after' => ['document_type' => $documentType]],
                allowedKeys: ['document_type'],
                businessId: $businessId,
            );
        } catch (Throwable) {
            abort(503, 'تعذر تسجيل الوصول إلى الوثيقة الخاصة.');
        }
    }

    /** @return array<string, string> */
    private function secureHeaders(string $mimeType): array
    {
        return [
            'Content-Type' => $mimeType,
            'Content-Disposition' => 'inline',
            'Cache-Control' => 'no-store, private',
            'X-Content-Type-Options' => 'nosniff',
        ];
    }
}
