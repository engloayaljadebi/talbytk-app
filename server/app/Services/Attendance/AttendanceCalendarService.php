<?php

declare(strict_types=1);

namespace App\Services\Attendance;

use Carbon\CarbonImmutable;
use DateTimeImmutable;
use DateTimeZone;
use DomainException;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use InvalidArgumentException;
use stdClass;

/** Internal calendar writes. Actor comes from authenticated server session, never request body. */
final class AttendanceCalendarService
{
    private function context(string $actor, string $business, string $member): stdClass
    {
        // Shared business lock with PIN service. All calendar writers must use this service.
        if (! DB::table('businesses')->where('id', $business)->where('status', 'active')->whereNull('deleted_at')->lockForUpdate()->first()) {
            throw new AuthorizationException('Attendance access denied.');
        }
        $a = DB::table('business_memberships')->where('business_id', $business)->where('user_id', $actor)->where('status', 'active')->lockForUpdate()->first();
        if (! $a || ! DB::table('users')->where('id', $actor)->where('status', 'active')->exists()) {
            throw new AuthorizationException('Attendance access denied.');
        }
        $roles = DB::table('membership_roles')->join('business_roles', 'business_roles.code', '=', 'membership_roles.role_code')->where('membership_roles.membership_id', $a->id)->where('business_roles.is_active', true)->pluck('business_roles.code')->all();
        if (! array_intersect($roles, ['owner', 'manager'])) {
            throw new AuthorizationException('Attendance access denied.');
        }
        $m = DB::table('business_memberships')->where('id', $member)->where('business_id', $business)->where('status', 'active')->lockForUpdate()->first();
        if (! $m || ! DB::table('users')->where('id', $m->user_id)->where('status', 'active')->exists()) {
            throw new AuthorizationException('Attendance access denied.');
        }
        $locations = DB::table('business_locations')->where('business_id', $business)->where('is_primary', true)->where('status', 'active')->whereNull('deleted_at')->lockForUpdate()->get();
        if ($locations->count() !== 1) {
            throw new DomainException('Exactly one active primary attendance location required.');
        }
        $location = $locations->first();
        if (! in_array($location->timezone, DateTimeZone::listIdentifiers(DateTimeZone::ALL_WITH_BC), true)) {
            throw new DomainException('Invalid location timezone.');
        }

        return $location;
    }

    private function date(string $s): string
    {
        $d = DateTimeImmutable::createFromFormat('!Y-m-d', $s, new DateTimeZone('UTC'));
        if (! $d || $d->format('Y-m-d') !== $s || ! preg_match('/^[1-9][0-9]{3}-[0-9]{2}-[0-9]{2}$/D', $s)) {
            throw new InvalidArgumentException('Invalid calendar date.');
        }

        return $s;
    }

    private function shift(string $s, int $days): string
    {
        return (new DateTimeImmutable($s, new DateTimeZone('UTC')))->modify(sprintf('%+d days', $days))->format('Y-m-d');
    }

    private function today(stdClass $location): string
    {
        return CarbonImmutable::now($location->timezone)->format('Y-m-d');
    }

    private function stamp(): string
    {
        return CarbonImmutable::now('UTC')->toIso8601String();
    }

    private function schedule(int $day, bool $rest, ?string $start, ?string $end, int $offset, string $from, ?string $to): array
    {
        $this->date($from);
        if ($to !== null) {
            $this->date($to);
        }
        if ($day < 1 || $day > 7 || ($to !== null && $to < $from)) {
            throw new InvalidArgumentException('Invalid schedule range.');
        }
        if ($rest) {
            if ($start !== null || $end !== null || $offset !== 0) {
                throw new InvalidArgumentException('Rest day must have no hours.');
            }
        } else {
            foreach ([$start, $end] as $t) {
                if ($t === null || ! preg_match('/^(?:[01][0-9]|2[0-3]):[0-5][0-9]:[0-5][0-9]$/D', $t)) {
                    throw new InvalidArgumentException('Invalid schedule time.');
                }
            }
            if (! (($offset === 0 && $end > $start) || ($offset === 1 && $end <= $start))) {
                throw new InvalidArgumentException('Invalid shift duration.');
            }
        }

        return ['day_of_week' => $day, 'is_rest_day' => $rest, 'starts_at' => $start, 'ends_at' => $end, 'end_day_offset' => $offset, 'effective_from' => $from, 'effective_to' => $to];
    }

    private function overlaps(string $a, ?string $b, string $c, ?string $d, int $day): bool
    {
        $lo = max($a, $c);
        $hi = $b === null ? $d : ($d === null ? $b : min($b, $d));
        if ($hi !== null && $hi < $lo) {
            return false;
        }
        $weekday = (int) (new DateTimeImmutable($lo, new DateTimeZone('UTC')))->format('N');
        $first = $this->shift($lo, ($day - $weekday + 7) % 7);

        return $hi === null || $first <= $hi;
    }

    private function guardOverlap(string $member, array $s): void
    {
        // Same weekday effective ranges must not intersect, even if no occurrence falls in the intersection.
        foreach (DB::table('employee_work_schedules')->where('business_membership_id', $member)->get() as $old) {
            $day = (int) $old->day_of_week;
            $newDay = $s['day_of_week'];
            if ($day === $newDay && ($old->effective_to === null || $old->effective_to >= $s['effective_from']) && ($s['effective_to'] === null || $s['effective_to'] >= $old->effective_from)) {
                throw new DomainException('Overlapping schedule versions.');
            }
            if ($s['is_rest_day'] || $old->is_rest_day) {
                continue;
            }
            // Adjacent-day overnight overlap, including Sunday -> Monday and effective range boundaries.
            if ((int) $old->end_day_offset === 1 && $newDay === ($day % 7) + 1 && $old->ends_at > $s['starts_at'] && $this->overlaps($s['effective_from'], $s['effective_to'], $this->shift($old->effective_from, 1), $old->effective_to === null ? null : $this->shift($old->effective_to, 1), $newDay)) {
                throw new DomainException('Overlapping overnight shifts.');
            }
            if ($s['end_day_offset'] === 1 && $day === ($newDay % 7) + 1 && $s['ends_at'] > $old->starts_at && $this->overlaps($old->effective_from, $old->effective_to, $this->shift($s['effective_from'], 1), $s['effective_to'] === null ? null : $this->shift($s['effective_to'], 1), $day)) {
                throw new DomainException('Overlapping overnight shifts.');
            }
        }
    }

    private function insertSchedule(string $member, stdClass $location, array $s): string
    {
        $this->guardOverlap($member, $s);
        $id = (string) Str::uuid();
        $now = $this->stamp();
        DB::table('employee_work_schedules')->insert($s + ['id' => $id, 'business_membership_id' => $member, 'business_location_id' => $location->id, 'version' => 1, 'created_at' => $now, 'updated_at' => $now]);

        return $id;
    }

    public function createSchedule(string $actor, string $business, string $member, int $day, bool $rest, ?string $start, ?string $end, int $offset, string $from, ?string $to = null): string
    {
        return DB::transaction(function () use ($actor, $business, $member, $day, $rest, $start, $end, $offset, $from, $to): string {
            $location = $this->context($actor, $business, $member);
            $s = $this->schedule($day, $rest, $start, $end, $offset, $from, $to);
            if ($from < $this->today($location)) {
                throw new DomainException('Historical schedule creation not supported.');
            }

            return $this->insertSchedule($member, $location, $s);
        });
    }

    public function reviseSchedule(string $actor, string $business, string $member, string $id, int $expectedVersion, bool $rest, ?string $start, ?string $end, int $offset, string $from): string
    {
        return DB::transaction(function () use ($actor, $business, $member, $id, $expectedVersion, $rest, $start, $end, $offset, $from): string {
            $location = $this->context($actor, $business, $member);
            $old = DB::table('employee_work_schedules')->where('id', $id)->where('business_membership_id', $member)->where('business_location_id', $location->id)->lockForUpdate()->first();
            if (! $old) {
                throw new AuthorizationException('Attendance access denied.');
            }
            if ((int) $old->version !== $expectedVersion) {
                throw new DomainException('Stale schedule version.');
            }
            $s = $this->schedule((int) $old->day_of_week, $rest, $start, $end, $offset, $from, $old->effective_to);
            if ($from <= $old->effective_from || $from <= $this->today($location)) {
                throw new DomainException('Revision must start after today and original start.');
            }
            DB::table('employee_work_schedules')->where('id', $id)->update(['effective_to' => $this->shift($from, -1), 'version' => $expectedVersion + 1, 'updated_at' => $this->stamp()]);

            return $this->insertSchedule($member, $location, $s);
        });
    }

    public function createLeave(string $actor, string $business, string $member, string $type, string $from, string $to, ?string $reason = null): string
    {
        return DB::transaction(function () use ($actor, $business, $member, $type, $from, $to, $reason): string {
            $location = $this->context($actor, $business, $member);
            $this->date($from);
            $this->date($to);
            if (! in_array($type, ['annual', 'sick', 'unpaid', 'other'], true) || $to < $from || ($reason !== null && mb_strlen($reason) > 2000)) {
                throw new InvalidArgumentException('Invalid leave.');
            }
            if ($from < $this->today($location)) {
                throw new DomainException('Historical leave creation not supported.');
            }
            if (DB::table('employee_leaves')->where('business_membership_id', $member)->whereNull('deleted_at')->where('starts_on', '<=', $to)->where('ends_on', '>=', $from)->exists()) {
                throw new DomainException('Overlapping leave.');
            }
            $id = (string) Str::uuid();
            $now = $this->stamp();
            DB::table('employee_leaves')->insert(['id' => $id, 'business_membership_id' => $member, 'type' => $type, 'starts_on' => $from, 'ends_on' => $to, 'reason' => $reason, 'recorded_by_user_id' => $actor, 'version' => 1, 'created_at' => $now, 'updated_at' => $now]);

            return $id;
        });
    }

    public function cancelLeave(string $actor, string $business, string $member, string $id, int $expectedVersion): int
    {
        return DB::transaction(function () use ($actor, $business, $member, $id, $expectedVersion): int {
            $location = $this->context($actor, $business, $member);
            $row = DB::table('employee_leaves')->where('id', $id)->where('business_membership_id', $member)->lockForUpdate()->first();
            if (! $row) {
                throw new AuthorizationException('Attendance access denied.');
            }
            if ((int) $row->version !== $expectedVersion || $row->deleted_at !== null) {
                throw new DomainException('Stale or cancelled leave.');
            }
            if ($row->starts_on <= $this->today($location)) {
                throw new DomainException('Started leave requires historical correction workflow.');
            }
            $now = $this->stamp();
            DB::table('employee_leaves')->where('id', $id)->update(['deleted_at' => $now, 'version' => $expectedVersion + 1, 'updated_at' => $now]);

            return $expectedVersion + 1;
        });
    }
}
