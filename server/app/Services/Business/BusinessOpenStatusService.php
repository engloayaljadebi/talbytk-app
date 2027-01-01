<?php

declare(strict_types=1);

namespace App\Services\Business;

use App\Models\AttendanceRecord;
use App\Models\BusinessDayOverride;
use App\Models\BusinessHour;
use App\Models\BusinessLocation;
use Carbon\CarbonImmutable;
use Illuminate\Support\Collection;

final class BusinessOpenStatusService
{
    /**
     * Calculate whether a business location is currently open based on its
     * weekly hours and date overrides in the location's timezone.
     *
     * @return array{is_open: bool|null, has_hours: bool, timezone: string}
     */
    public function forLocation(
        BusinessLocation $location,
        ?CarbonImmutable $now = null,
    ): array {
        $timezone = $this->resolveTimezone($location->timezone);
        $localNow = ($now ?? CarbonImmutable::now($timezone))->setTimezone($timezone);

        $todayDate = $localNow->toDateString();
        $yesterdayDate = $localNow->subDay()->toDateString();

        // Read-only check: if any employee is currently clocked in today or on an
        // open overnight shift from yesterday (check_in_at set, check_out_at null,
        // and check-in not rejected), consider the location open.
        if ($this->hasActiveStaffAttendance($location, $yesterdayDate, $todayDate)) {
            return [
                'is_open' => true,
                'has_hours' => true,
                'timezone' => $timezone,
            ];
        }

        $weeklyHours = $location->relationLoaded('hours')
            ? $location->hours
            : $location->hours()->get();

        $overrides = $location->relationLoaded('dayOverrides')
            ? $location->dayOverrides
            : $location->dayOverrides()
                ->whereIn('date', [$yesterdayDate, $todayDate])
                ->with('intervals')
                ->get();

        $todayOverride = $this->findOverrideForDate($overrides, $todayDate);
        $yesterdayOverride = $this->findOverrideForDate($overrides, $yesterdayDate);

        $hasHours = $weeklyHours->isNotEmpty()
            || $todayOverride !== null
            || $yesterdayOverride !== null;

        if (! $hasHours) {
            return [
                'is_open' => null,
                'has_hours' => false,
                'timezone' => $timezone,
            ];
        }

        // 1. Check yesterday's intervals that spill past midnight into today.
        $yesterdayIntervals = $this->resolveIntervalsForDate(
            $localNow->subDay()->dayOfWeekIso,
            $weeklyHours,
            $yesterdayOverride,
        );

        foreach ($yesterdayIntervals as $interval) {
            if (((int) ($interval['end_day_offset'] ?? 0)) !== 1) {
                continue;
            }

            $start = CarbonImmutable::parse(
                $yesterdayDate.' '.$interval['opens_at'],
                $timezone,
            );
            $end = CarbonImmutable::parse(
                $todayDate.' '.$interval['closes_at'],
                $timezone,
            );

            if ($localNow->greaterThanOrEqualTo($start) && $localNow->lessThan($end)) {
                return [
                    'is_open' => true,
                    'has_hours' => true,
                    'timezone' => $timezone,
                ];
            }
        }

        // 2. Check today's intervals.
        $todayIntervals = $this->resolveIntervalsForDate(
            $localNow->dayOfWeekIso,
            $weeklyHours,
            $todayOverride,
        );

        foreach ($todayIntervals as $interval) {
            $offset = (int) ($interval['end_day_offset'] ?? 0);
            $start = CarbonImmutable::parse(
                $todayDate.' '.$interval['opens_at'],
                $timezone,
            );
            $endDate = $offset === 1 ? $localNow->addDay()->toDateString() : $todayDate;
            $end = CarbonImmutable::parse(
                $endDate.' '.$interval['closes_at'],
                $timezone,
            );

            if ($localNow->greaterThanOrEqualTo($start) && $localNow->lessThan($end)) {
                return [
                    'is_open' => true,
                    'has_hours' => true,
                    'timezone' => $timezone,
                ];
            }
        }

        return [
            'is_open' => false,
            'has_hours' => true,
            'timezone' => $timezone,
        ];
    }

    /**
     * @param  Collection<int, BusinessDayOverride>  $overrides
     */
    private function findOverrideForDate(
        Collection $overrides,
        string $dateString,
    ): ?BusinessDayOverride {
        return $overrides->first(
            static fn (BusinessDayOverride $override): bool => $override->date?->toDateString() === $dateString,
        );
    }

    /**
     * @param  Collection<int, BusinessHour>  $weeklyHours
     * @return list<array{opens_at: string, closes_at: string, end_day_offset: int}>
     */
    private function resolveIntervalsForDate(
        int $dayOfWeekIso,
        Collection $weeklyHours,
        ?BusinessDayOverride $override,
    ): array {
        if ($override !== null) {
            if ($override->mode === 'closed') {
                return [];
            }

            $intervals = $override->relationLoaded('intervals')
                ? $override->intervals
                : $override->intervals()->get();

            return $intervals
                ->map(static fn ($interval): array => [
                    'opens_at' => (string) $interval->opens_at,
                    'closes_at' => (string) $interval->closes_at,
                    'end_day_offset' => (int) ($interval->end_day_offset ?? 0),
                ])
                ->values()
                ->all();
        }

        return $weeklyHours
            ->filter(static fn ($hour): bool => (int) $hour->day_of_week === $dayOfWeekIso)
            ->map(static fn ($hour): array => [
                'opens_at' => (string) $hour->opens_at,
                'closes_at' => (string) $hour->closes_at,
                'end_day_offset' => (int) ($hour->end_day_offset ?? 0),
            ])
            ->values()
            ->all();
    }

    private function hasActiveStaffAttendance(
        BusinessLocation $location,
        string $yesterdayDate,
        string $todayDate,
    ): bool {
        return AttendanceRecord::query()
            ->where('business_location_id', $location->id)
            ->whereIn('work_date', [$yesterdayDate, $todayDate])
            ->whereNotNull('check_in_at')
            ->whereNull('check_out_at')
            ->where(function ($query): void {
                $query
                    ->whereNull('check_in_approval_status')
                    ->orWhere('check_in_approval_status', '<>', 'rejected');
            })
            ->exists();
    }

    private function resolveTimezone(?string $timezone): string
    {
        $candidate = trim((string) $timezone);

        if ($candidate !== '' && in_array($candidate, timezone_identifiers_list(), true)) {
            return $candidate;
        }

        return 'Asia/Aden';
    }
}
