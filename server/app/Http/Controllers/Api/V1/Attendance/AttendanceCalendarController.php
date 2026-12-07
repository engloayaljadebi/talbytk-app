<?php

declare(strict_types=1);

namespace App\Http\Controllers\Api\V1\Attendance;

use App\Services\Attendance\AttendanceCalendarService;
use DomainException;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;
use InvalidArgumentException;
use Throwable;

final class AttendanceCalendarController
{
    private function reply(array $data, int $status): JsonResponse
    {
        return response()->json($data, $status, ['Cache-Control' => 'no-store, private']);
    }

    private function body(Request $request, array $required, array $optional = []): array
    {
        if (! $request->isJson() || $request->query->count() !== 0 || strlen($request->getContent()) > 16384) {
            throw new InvalidArgumentException('Invalid request.');
        }
        $object = json_decode($request->getContent(), false, 8);
        if (! $object instanceof \stdClass) {
            throw new InvalidArgumentException('Invalid JSON object.');
        }
        $data = (array) $object;
        if (array_diff(array_keys($required), array_keys($data)) || array_diff(array_keys($data), array_keys($required + $optional))) {
            throw new InvalidArgumentException('Invalid fields.');
        }
        foreach ($required + $optional as $key => $type) {
            if (! array_key_exists($key, $data)) {
                continue;
            }
            $value = $data[$key];
            $valid = match ($type) {
                'int' => is_int($value), 'version' => is_int($value) && $value >= 1 && $value < PHP_INT_MAX,
                'bool' => is_bool($value), 'string' => is_string($value),
                'nullable_string' => $value === null || is_string($value), default => false,
            };
            if (! $valid) {
                throw new InvalidArgumentException('Invalid field type.');
            }
        }

        return $data;
    }

    public function createSchedule(Request $request, string $business, string $membership): JsonResponse
    {
        return $this->perform($request, $business, $membership, 'schedule');
    }

    public function reviseSchedule(Request $request, string $business, string $membership, string $schedule): JsonResponse
    {
        return $this->perform($request, $business, $membership, 'revise', $schedule);
    }

    public function createLeave(Request $request, string $business, string $membership): JsonResponse
    {
        return $this->perform($request, $business, $membership, 'leave');
    }

    public function cancelLeave(Request $request, string $business, string $membership, string $leave): JsonResponse
    {
        return $this->perform($request, $business, $membership, 'cancel', $leave);
    }

    private function perform(Request $request, string $business, string $membership, string $operation, ?string $id = null): JsonResponse
    {
        try {
            if (config('attendance_calendar.api_enabled') !== true) {
                return $this->reply(['message' => 'Attendance calendar unavailable.'], 503);
            }
            $actor = $request->user();
            if (! $actor) {
                return $this->reply(['message' => 'Unauthenticated.'], 401);
            }
            $actorId = (string) $actor->getAuthIdentifier();
            $service = new AttendanceCalendarService;
            $shift = ['is_rest_day' => 'bool', 'starts_at' => 'nullable_string', 'ends_at' => 'nullable_string', 'end_day_offset' => 'int', 'effective_from' => 'string'];
            if ($operation === 'schedule') {
                $d = $this->body($request, ['day_of_week' => 'int'] + $shift, ['effective_to' => 'nullable_string']);
                $created = $service->createSchedule($actorId, $business, $membership, $d['day_of_week'], $d['is_rest_day'], $d['starts_at'], $d['ends_at'], $d['end_day_offset'], $d['effective_from'], $d['effective_to'] ?? null);

                return $this->reply(['id' => $created, 'version' => 1], 201);
            }
            if ($operation === 'revise') {
                $d = $this->body($request, ['expected_version' => 'version'] + $shift);
                $created = $service->reviseSchedule($actorId, $business, $membership, $id, $d['expected_version'], $d['is_rest_day'], $d['starts_at'], $d['ends_at'], $d['end_day_offset'], $d['effective_from']);

                return $this->reply(['id' => $created, 'version' => 1, 'previous_id' => $id, 'previous_version' => $d['expected_version'] + 1], 201);
            }
            if ($operation === 'leave') {
                $d = $this->body($request, ['type' => 'string', 'starts_on' => 'string', 'ends_on' => 'string'], ['reason' => 'nullable_string']);
                $created = $service->createLeave($actorId, $business, $membership, $d['type'], $d['starts_on'], $d['ends_on'], $d['reason'] ?? null);

                return $this->reply(['id' => $created, 'version' => 1], 201);
            }
            if ($operation === 'cancel') {
                $d = $this->body($request, ['expected_version' => 'version']);
                $version = $service->cancelLeave($actorId, $business, $membership, $id, $d['expected_version']);

                return $this->reply(['id' => $id, 'version' => $version], 200);
            }

            return $this->reply(['message' => 'Invalid operation.'], 422);
        } catch (AuthorizationException) {
            return $this->reply(['message' => 'Attendance access denied.'], 403);
        } catch (InvalidArgumentException) {
            return $this->reply(['message' => 'Invalid calendar data.'], 422);
        } catch (DomainException) {
            return $this->reply(['message' => 'Calendar conflict or operation not permitted.'], 409);
        } catch (Throwable $e) {
            Log::error('Attendance calendar operation failed.', ['exception_type' => get_class($e)]);

            return $this->reply(['message' => 'Attendance calendar unavailable.'], 503);
        }
    }
}
