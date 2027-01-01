<?php

/*
|--------------------------------------------------------------------------
| خدمة استخراج العنوان من الإحداثيات - ReverseGeocodingService
|--------------------------------------------------------------------------
|
| المسؤوليات:
| - استدعاء Nominatim من الخادم فقط مع User-Agent واضح من الإعدادات.
| - التخزين المؤقت بمفتاح من إحداثيات مقربة إلى 4 خانات عشرية.
| - فرض حد طلب واحد في الثانية للتطبيق كله باستخدام Laravel Cache Lock.
| - عدم تعليق الطلب طويلاً إذا كان القفل مشغولاً.
|
*/

namespace App\Services\Geocoding;

use App\Support\GovernorateNormalizer;
use Illuminate\Contracts\Cache\LockTimeoutException;
use Illuminate\Http\Client\ConnectionException;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;
use RuntimeException;

class ReverseGeocodingService
{
    public const ERROR_BUSY = 'GEOCODING_BUSY';

    public const ERROR_UNAVAILABLE = 'GEOCODING_UNAVAILABLE';

    private const LOCK_KEY = 'geocoding:nominatim:rate_limit';

    private const LAST_REQUEST_KEY = 'geocoding:nominatim:last_request_at';

    /**
     * @return array{
     *   country_code: string|null,
     *   administrative_area: string|null,
     *   locality: string|null,
     *   district: string|null,
     *   street_address: string|null
     * }
     */
    public function reverse(float $lat, float $lng): array
    {
        $roundedLat = round($lat, 4);
        $roundedLng = round($lng, 4);
        $cacheKey = sprintf('geocoding:reverse:%.4f:%.4f', $roundedLat, $roundedLng);

        $cached = Cache::get($cacheKey);
        if (is_array($cached)) {
            return $cached;
        }

        $lockWaitSeconds = max(1, (int) config('geocoding.rate_limit_lock_wait_seconds', 2));
        $lockTtlSeconds = max(5, (int) config('geocoding.rate_limit_lock_ttl_seconds', 10));
        $rateLimitSeconds = max(0.0, (float) config('geocoding.rate_limit_seconds', 1.0));

        $lock = Cache::lock(self::LOCK_KEY, $lockTtlSeconds);

        try {
            $lock->block($lockWaitSeconds);
        } catch (LockTimeoutException) {
            throw new RuntimeException(
                'خدمة تحديد العنوان مشغولة حالياً، يمكنك إعادة المحاولة أو إدخال العنوان يدوياً.',
                429,
            );
        }

        try {
            // Re-check cache in case a preceding request populated it while we waited.
            $cached = Cache::get($cacheKey);
            if (is_array($cached)) {
                return $cached;
            }

            $lastRequestAt = Cache::get(self::LAST_REQUEST_KEY);
            if (is_numeric($lastRequestAt) && $rateLimitSeconds > 0) {
                $elapsed = microtime(true) - (float) $lastRequestAt;
                $remaining = $rateLimitSeconds - $elapsed;

                if ($remaining > 0) {
                    if ($remaining > $lockWaitSeconds) {
                        throw new RuntimeException(
                            'خدمة تحديد العنوان مشغولة حالياً، يمكنك إعادة المحاولة أو إدخال العنوان يدوياً.',
                            429,
                        );
                    }

                    usleep((int) ceil($remaining * 1_000_000));
                }
            }

            Cache::put(
                self::LAST_REQUEST_KEY,
                microtime(true),
                now()->addMinutes(5),
            );

            $result = $this->fetchFromNominatim($roundedLat, $roundedLng);

            $cacheTtlSeconds = max(60, (int) config('geocoding.cache_ttl_seconds', 2592000));
            Cache::put($cacheKey, $result, now()->addSeconds($cacheTtlSeconds));

            return $result;
        } finally {
            optional($lock)->release();
        }
    }

    /**
     * @return array{
     *   country_code: string|null,
     *   administrative_area: string|null,
     *   locality: string|null,
     *   district: string|null,
     *   street_address: string|null
     * }
     */
    private function fetchFromNominatim(float $lat, float $lng): array
    {
        $url = (string) config('geocoding.nominatim_url', 'https://nominatim.openstreetmap.org/reverse');
        $userAgent = (string) config('geocoding.user_agent', 'TalbytkApp/1.0');
        $timeoutSeconds = max(1, (int) config('geocoding.timeout_seconds', 5));
        $connectTimeoutSeconds = min(2, $timeoutSeconds);

        try {
            $response = Http::connectTimeout($connectTimeoutSeconds)
                ->timeout($timeoutSeconds)
                ->withHeaders([
                    'User-Agent' => $userAgent,
                    'Accept' => 'application/json',
                ])
                ->get($url, [
                    'format' => 'jsonv2',
                    'addressdetails' => 1,
                    'accept-language' => 'ar',
                    'lat' => $lat,
                    'lon' => $lng,
                ]);
        } catch (ConnectionException) {
            throw new RuntimeException(
                'تعذر الاتصال بخدمة تحديد العنوان حالياً، يمكنك إعادة المحاولة أو إدخال العنوان يدوياً.',
                503,
            );
        }

        if (! $response->successful()) {
            throw new RuntimeException(
                'تعذر استخراج العنوان حالياً، يمكنك إعادة المحاولة أو إدخال العنوان يدوياً.',
                503,
            );
        }

        $payload = $response->json();
        $address = is_array($payload['address'] ?? null) ? $payload['address'] : [];

        return $this->mapAddress($address);
    }

    /**
     * @param  array<string, mixed>  $address
     * @return array{
     *   country_code: string|null,
     *   administrative_area: string|null,
     *   locality: string|null,
     *   district: string|null,
     *   street_address: string|null
     * }
     */
    private function mapAddress(array $address): array
    {
        $rawCountryCode = $this->firstString($address, ['country_code']);
        $countryCode = $rawCountryCode !== null ? strtoupper($rawCountryCode) : null;

        $rawAdministrativeArea = $this->firstString($address, [
            'state',
            'region',
            'province',
            'ISO3166-2-lvl4',
        ]);

        // For ISO codes or unmatched strings, GovernorateNormalizer returns null without guessing.
        $administrativeArea = GovernorateNormalizer::normalize($rawAdministrativeArea);

        $district = $this->firstString($address, [
            'county',
            'state_district',
            'district',
        ]);

        $locality = $this->firstString($address, [
            'city',
            'town',
            'village',
            'municipality',
            'hamlet',
        ]) ?? $district;

        $street = $this->firstString($address, [
            'road',
            'pedestrian',
            'street',
            'residential',
        ]);

        $houseNumber = $this->firstString($address, ['house_number']);
        $streetAddress = null;

        if ($street !== null && $houseNumber !== null) {
            $streetAddress = "{$street} {$houseNumber}";
        } elseif ($street !== null) {
            $streetAddress = $street;
        }

        return [
            'country_code' => $countryCode,
            'administrative_area' => $administrativeArea,
            'locality' => $locality,
            'district' => $district,
            'street_address' => $streetAddress,
        ];
    }

    /**
     * @param  array<string, mixed>  $source
     * @param  list<string>  $keys
     */
    private function firstString(array $source, array $keys): ?string
    {
        foreach ($keys as $key) {
            $value = $source[$key] ?? null;
            if (is_string($value)) {
                $trimmed = trim($value);
                if ($trimmed !== '') {
                    return $trimmed;
                }
            }
        }

        return null;
    }
}
