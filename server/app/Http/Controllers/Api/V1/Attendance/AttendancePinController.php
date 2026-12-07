<?php

declare(strict_types=1);

namespace App\Http\Controllers\Api\V1\Attendance;

use App\Services\Attendance\AttendancePinCodec;
use App\Services\Attendance\AttendancePinService;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;
use Throwable;

final class AttendancePinController
{
    private function response(array $data, int $status = 200): JsonResponse
    {
        return response()->json($data, $status, [
            'Cache-Control' => 'no-store, private',
            'Pragma' => 'no-cache',
        ]);
    }

    private function service(): ?AttendancePinService
    {
        $pepper = config('attendance.pin_pepper');
        if (config('attendance.pin_api_enabled') !== true || ! is_string($pepper) || strlen($pepper) < 32) {
            return null;
        }

        return new AttendancePinService(new AttendancePinCodec($pepper));
    }

    private function pin(Request $request): ?string
    {
        // Accept only a JSON body, never a PIN in URL/query parameters.
        if (! $request->isJson() || $request->query->count() !== 0) {
            return null;
        }
        $data = json_decode($request->getContent(), true, 8);
        if (! is_array($data) || array_keys($data) !== ['pin'] || ! is_string($data['pin']) || ! AttendancePinCodec::validPin($data['pin'])) {
            return null;
        }

        return $data['pin'];
    }

    public function set(Request $request, string $business, string $membership): JsonResponse
    {
        return $this->perform($request, $business, $membership, 'set');
    }

    public function revoke(Request $request, string $business, string $membership): JsonResponse
    {
        return $this->perform($request, $business, $membership, 'revoke');
    }

    public function provision(Request $request, string $business, string $membership): JsonResponse
    {
        return $this->perform($request, $business, $membership, 'provision');
    }

    private function perform(Request $request, string $business, string $membership, string $operation): JsonResponse
    {
        try {
            $service = $this->service();
            if ($service === null) {
                return $this->response(['message' => 'Attendance PIN service unavailable.'], 503);
            }
            $actor = $request->user();
            if ($actor === null) {
                return $this->response(['message' => 'Unauthenticated.'], 401);
            }
            $actorId = (string) $actor->getAuthIdentifier();
            if ($operation === 'revoke') {
                if ($request->query->count() !== 0 || $request->getContent() !== '') {
                    return $this->response(['message' => 'Unexpected request data.'], 422);
                }
                $version = $service->revoke($actorId, $business, $membership);

                return $this->response(['pin_version' => $version]);
            }
            $pin = $this->pin($request);
            if ($pin === null) {
                return $this->response(['message' => 'PIN must be a string of 4 to 8 ASCII digits.'], 422);
            }
            if ($operation === 'set') {
                $version = $service->setPin($actorId, $business, $membership, $pin);

                return $this->response(['pin_version' => $version]);
            }
            $material = $service->provision($actorId, $business, $membership, $pin);
            if ($material === null) {
                // Same message for missing, wrong, locked and revoked PIN.
                return $this->response(['message' => 'Attendance PIN verification denied.'], 422);
            }

            return $this->response($material);
        } catch (AuthorizationException) {
            return $this->response(['message' => 'Attendance access denied.'], 403);
        } catch (Throwable $error) {
            // Do not expose SQL bindings, request bodies, PINs, verifier or pepper.
            Log::error('Attendance PIN API operation failed.', ['exception_type' => get_class($error)]);

            return $this->response(['message' => 'Attendance PIN service unavailable.'], 503);
        }
    }
}
