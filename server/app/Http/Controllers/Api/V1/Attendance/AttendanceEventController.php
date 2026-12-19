<?php

declare(strict_types=1);

namespace App\Http\Controllers\Api\V1\Attendance;

use App\Services\Attendance\AttendanceReviewService;
use App\Services\Attendance\AttendanceSyncService;
use DomainException;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;
use InvalidArgumentException;
use Throwable;

final class AttendanceEventController
{
    private function reply(array $data, int $status): JsonResponse
    {
        return response()->json($data, $status, ['Cache-Control' => 'no-store, private']);
    }

    private function body(Request $request): array
    {
        if (! $request->isJson() || $request->query->count() !== 0 || strlen($request->getContent()) > 16384) {
            throw new InvalidArgumentException('Invalid request.');
        }
        $object = json_decode($request->getContent(), false, 8);
        if (! $object instanceof \stdClass) {
            throw new InvalidArgumentException('Invalid JSON object.');
        }

        return (array) $object;
    }

    public function sync(Request $request, string $business): JsonResponse
    {
        return $this->perform($request, $business, null);
    }

    public function review(Request $request, string $business, string $record): JsonResponse
    {
        return $this->perform($request, $business, $record);
    }

    private function perform(Request $request, string $business, ?string $record): JsonResponse
    {
        try {
            if (config('attendance_events.api_enabled') !== true) {
                return $this->reply(['code' => 'attendance_disabled', 'message' => 'Attendance events unavailable.'], 503);
            }
            $actor = $request->user();
            if (! $actor) {
                return $this->reply(['code' => 'unauthenticated', 'message' => 'Unauthenticated.'], 401);
            }
            $actorId = (string) $actor->getAuthIdentifier();
            $body = $this->body($request);
            if ($record === null) {
                $result = (new AttendanceSyncService)->accept($actorId, $business, $body);

                return $this->reply($result, 200);
            }
            $required = ['event', 'decision', 'expected_version'];
            if (array_diff($required, array_keys($body)) || array_diff(array_keys($body), array_merge($required, ['reason', 'official_at']))) {
                throw new InvalidArgumentException('Invalid review fields.');
            }
            if (! is_string($body['event']) || ! is_string($body['decision']) || ! is_int($body['expected_version']) || $body['expected_version'] < 1 || $body['expected_version'] >= PHP_INT_MAX) {
                throw new InvalidArgumentException('Invalid review field type.');
            }
            foreach (['reason', 'official_at'] as $field) {
                if (isset($body[$field]) && ! is_string($body[$field])) {
                    throw new InvalidArgumentException('Invalid review field type.');
                }
            }
            $result = (new AttendanceReviewService)->decide($actorId, $business, $record, $body['event'], $body['decision'], $body['expected_version'], $body['reason'] ?? null, $body['official_at'] ?? null);

            return $this->reply($result, 200);
        } catch (AuthorizationException) {
            return $this->reply(['code' => 'attendance_forbidden', 'message' => 'Attendance access denied.'], 403);
        } catch (InvalidArgumentException) {
            return $this->reply(['code' => 'invalid_attendance_request', 'message' => 'Invalid attendance data.'], 422);
        } catch (DomainException $e) {
            // Stable API codes; do not expose raw internal exception messages.
            $code = match ($e->getMessage()) {
                'Accepted check-in dependency required.' => 'check_in_dependency_required',
                'Idempotency payload conflict.' => 'idempotency_conflict',
                'Attendance already exists for this work date.' => 'attendance_already_exists',
                'Attendance period is already open.' => 'attendance_period_open',
                'Stale attendance version.' => 'stale_attendance_version',
                default => 'attendance_conflict',
            };

            return $this->reply(['code' => $code, 'message' => 'Attendance conflict or operation not permitted.'], 409);
        } catch (Throwable $e) {
            Log::error('Attendance event operation failed.', ['exception_type' => get_class($e)]);

            return $this->reply(['code' => 'attendance_unavailable', 'message' => 'Attendance events unavailable.'], 503);
        }
    }
}
