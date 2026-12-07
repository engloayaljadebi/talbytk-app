<?php

declare(strict_types=1);

namespace App\Http\Controllers\Api\V1\Attendance;

use App\Services\Attendance\AttendanceHistoryService;
use App\Services\Attendance\AttendanceSnapshotService;
use DomainException;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;
use InvalidArgumentException;
use Throwable;

final class AttendanceReadController
{
    private function reply(array $data, int $status): JsonResponse
    {
        return response()->json($data, $status, ['Cache-Control' => 'no-store, private']);
    }

    public function snapshot(Request $request, string $business): JsonResponse
    {
        return $this->read($request, $business, false);
    }

    public function history(Request $request, string $business): JsonResponse
    {
        return $this->read($request, $business, true);
    }

    private function read(Request $request, string $business, bool $history): JsonResponse
    {
        try {
            if (config('attendance_read.api_enabled') !== true) {
                return $this->reply(['code' => 'attendance_disabled', 'message' => 'Attendance reads unavailable.'], 503);
            }
            $actor = $request->user();
            if (! $actor) {
                return $this->reply(['code' => 'unauthenticated', 'message' => 'Unauthenticated.'], 401);
            }
            if ($request->getContent() !== '') {
                throw new InvalidArgumentException('GET body not allowed.');
            }
            $actorId = (string) $actor->getAuthIdentifier();
            $query = $request->query->all();
            if (! $history) {
                if ($query !== []) {
                    throw new InvalidArgumentException('Unexpected query.');
                }

                return $this->reply((new AttendanceSnapshotService)->read($actorId, $business), 200);
            }
            $keys = ['from_work_date', 'to_work_date'];
            if (count($query) !== 2 || array_diff($keys, array_keys($query))) {
                throw new InvalidArgumentException('Invalid query fields.');
            }
            foreach ($keys as $key) {
                if (! is_string($query[$key]) || ! preg_match('/^[0-9]{4}-[0-9]{2}-[0-9]{2}$/D', $query[$key])) {
                    throw new InvalidArgumentException('Invalid date.');
                }
            }
            // Reject ambiguous duplicate parameters as well as unknown/array fields.
            $raw = (string) $request->server->get('QUERY_STRING', '');
            $names = [];
            foreach (explode('&', $raw) as $pair) {
                $names[] = urldecode(explode('=', $pair, 2)[0]);
            }
            sort($names);
            sort($keys);
            if ($names !== $keys) {
                throw new InvalidArgumentException('Ambiguous query.');
            }

            return $this->reply((new AttendanceHistoryService)->read($actorId, $business, $query['from_work_date'], $query['to_work_date']), 200);
        } catch (AuthorizationException) {
            return $this->reply(['code' => 'attendance_forbidden', 'message' => 'Attendance access denied.'], 403);
        } catch (InvalidArgumentException) {
            return $this->reply(['code' => 'invalid_attendance_request', 'message' => 'Invalid attendance read parameters.'], 422);
        } catch (DomainException) {
            return $this->reply(['code' => 'attendance_read_conflict', 'message' => 'Attendance context or range unavailable.'], 409);
        } catch (Throwable $e) {
            Log::error('Attendance read failed.', ['exception_type' => get_class($e)]);

            return $this->reply(['code' => 'attendance_unavailable', 'message' => 'Attendance reads unavailable.'], 503);
        }
    }
}
