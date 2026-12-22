<?php

namespace Tests\Feature\Geocoding;

use App\Support\GovernorateNormalizer;
use Illuminate\Http\Client\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\Http;
use Tests\TestCase;

class ReverseGeocodingTest extends TestCase
{
    protected function setUp(): void
    {
        parent::setUp();

        Cache::flush();

        config([
            'geocoding.nominatim_url' => 'https://nominatim.example.test/reverse',
            'geocoding.user_agent' => 'TalbytkApp/1.0 (ops@example.test)',
            'geocoding.timeout_seconds' => 3,
            'geocoding.cache_ttl_seconds' => 3600,
            'geocoding.rate_limit_seconds' => 1.0,
            'geocoding.rate_limit_lock_wait_seconds' => 1,
            'geocoding.rate_limit_lock_ttl_seconds' => 5,
        ]);
    }

    public function test_reverse_geocoding_returns_normalized_address_and_sends_required_headers_and_params(): void
    {
        Http::fake([
            'https://nominatim.example.test/reverse*' => Http::response([
                'address' => [
                    'road' => 'شارع حدة',
                    'house_number' => '12',
                    'neighbourhood' => 'حي حدة',
                    'suburb' => 'حدة',
                    'city_district' => 'منطقة حدة',
                    'city' => 'صنعاء',
                    'county' => 'مديرية السبعين',
                    'state' => 'محافظة أمانة العاصمة',
                    'ISO3166-2-lvl4' => 'YE-SA',
                    'country' => 'اليمن',
                    'country_code' => 'ye',
                ],
            ], 200),
        ]);

        $response = $this->getJson('/api/v1/geocoding/reverse?lat=15.36944&lng=44.19101');

        $response
            ->assertOk()
            ->assertExactJson([
                'data' => [
                    'country_code' => 'YE',
                    'administrative_area' => 'أمانة العاصمة',
                    'locality' => 'صنعاء',
                    'district' => 'مديرية السبعين',
                    'street_address' => 'شارع حدة 12',
                ],
            ]);

        Http::assertSent(function (Request $request): bool {
            return $request->hasHeader('User-Agent', 'TalbytkApp/1.0 (ops@example.test)')
                && $request['format'] === 'jsonv2'
                && (string) $request['addressdetails'] === '1'
                && $request['accept-language'] === 'ar'
                && (float) $request['lat'] === 15.3694
                && (float) $request['lon'] === 44.191;
        });
    }

    public function test_reverse_geocoding_caches_results_using_4_decimal_rounded_coordinates(): void
    {
        Http::fake([
            'https://nominatim.example.test/reverse*' => Http::response([
                'address' => [
                    'country_code' => 'ye',
                    'state' => 'محافظة تعز',
                    'town' => 'تعز',
                ],
            ], 200),
        ]);

        $this->getJson('/api/v1/geocoding/reverse?lat=13.57951&lng=44.02091')
            ->assertOk()
            ->assertJsonPath('data.administrative_area', 'تعز')
            ->assertJsonPath('data.locality', 'تعز')
            ->assertJsonPath('data.district', null)
            ->assertJsonPath('data.street_address', null);

        // Same coordinates when rounded to 4 decimal places -> must hit cache.
        $this->getJson('/api/v1/geocoding/reverse?lat=13.57954&lng=44.02094')
            ->assertOk()
            ->assertJsonPath('data.administrative_area', 'تعز');

        Http::assertSentCount(1);
    }

    public function test_missing_fields_return_null_and_unknown_governorate_is_not_guessed(): void
    {
        Http::fake([
            'https://nominatim.example.test/reverse*' => Http::response([
                'address' => [
                    'country_code' => 'ye',
                    'state' => 'منطقة غير معروفة',
                ],
            ], 200),
        ]);

        $this->getJson('/api/v1/geocoding/reverse?lat=15.0000&lng=45.0000')
            ->assertOk()
            ->assertExactJson([
                'data' => [
                    'country_code' => 'YE',
                    'administrative_area' => null,
                    'locality' => null,
                    'district' => null,
                    'street_address' => null,
                ],
            ]);
    }

    public function test_validates_latitude_and_longitude(): void
    {
        $this->getJson('/api/v1/geocoding/reverse')
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['lat', 'lng']);

        $this->getJson('/api/v1/geocoding/reverse?lat=99&lng=200')
            ->assertUnprocessable()
            ->assertJsonValidationErrors(['lat', 'lng']);
    }

    public function test_returns_429_promptly_when_rate_limit_lock_is_busy(): void
    {
        Http::fake();

        $lock = Cache::lock('geocoding:nominatim:rate_limit', 10);
        $this->assertTrue($lock->get());

        try {
            $startedAt = microtime(true);

            $this->getJson('/api/v1/geocoding/reverse?lat=15.3500&lng=44.2000')
                ->assertStatus(429)
                ->assertHeader('Retry-After', '1')
                ->assertJsonPath('code', 'GEOCODING_BUSY');

            $elapsed = microtime(true) - $startedAt;
            $this->assertLessThan(2.5, $elapsed);

            Http::assertNothingSent();
        } finally {
            $lock->release();
        }
    }

    public function test_returns_503_when_nominatim_fails_and_does_not_cache_failure(): void
    {
        Http::fake([
            'https://nominatim.example.test/reverse*' => Http::sequence()
                ->push(['error' => 'upstream down'], 500)
                ->push([
                    'address' => [
                        'country_code' => 'ye',
                        'state' => 'محافظة عدن',
                        'city' => 'عدن',
                    ],
                ], 200),
        ]);

        $this->getJson('/api/v1/geocoding/reverse?lat=12.7855&lng=45.0187')
            ->assertStatus(503)
            ->assertJsonPath('code', 'GEOCODING_UNAVAILABLE');

        // Wait past the 1s rate limit window to verify failure was not cached.
        Cache::forget('geocoding:nominatim:last_request_at');

        $this->getJson('/api/v1/geocoding/reverse?lat=12.7855&lng=45.0187')
            ->assertOk()
            ->assertJsonPath('data.administrative_area', 'عدن')
            ->assertJsonPath('data.locality', 'عدن');

        Http::assertSentCount(2);
    }

    public function test_governorate_normalizer_handles_all_canonical_values_and_strips_prefix(): void
    {
        foreach (GovernorateNormalizer::CANONICAL as $governorate) {
            $this->assertSame($governorate, GovernorateNormalizer::normalize($governorate));
            $this->assertSame($governorate, GovernorateNormalizer::normalize("محافظة {$governorate}"));
        }

        $this->assertSame('أمانة العاصمة', GovernorateNormalizer::normalize('محافظة أمانة العاصمة'));
        $this->assertSame('صنعاء', GovernorateNormalizer::normalize('Sana\'a Governorate'));
        $this->assertSame('حضرموت', GovernorateNormalizer::normalize('Hadhramaut'));
        $this->assertSame('الحديدة', GovernorateNormalizer::normalize('محافظه الحديده'));
        $this->assertSame('سقطرى', GovernorateNormalizer::normalize('Socotra'));

        $this->assertNull(GovernorateNormalizer::normalize(null));
        $this->assertNull(GovernorateNormalizer::normalize(''));
        $this->assertNull(GovernorateNormalizer::normalize('محافظة'));
        $this->assertNull(GovernorateNormalizer::normalize('مكة المكرمة'));
        $this->assertNull(GovernorateNormalizer::normalize('الرياض'));
    }

    public function test_district_prefers_county_and_state_district_and_ignores_neighborhood_only(): void
    {
        Http::fake([
            'https://nominatim.example.test/reverse*' => Http::sequence()
                ->push([
                    'address' => [
                        'country_code' => 'ye',
                        'state' => 'محافظة إب',
                        'state_district' => 'مديرية المشنة',
                        'suburb' => 'حي المشنة',
                    ],
                ], 200)
                ->push([
                    'address' => [
                        'country_code' => 'ye',
                        'state' => 'محافظة عدن',
                        'city' => 'عدن',
                        'suburb' => 'كريتر',
                        'neighbourhood' => 'حارة القطيع',
                        'city_district' => 'منطقة صيرة',
                    ],
                ], 200),
        ]);

        // Rural/district-only: state_district populates district and falls back into locality.
        $this->getJson('/api/v1/geocoding/reverse?lat=13.9667&lng=44.1833')
            ->assertOk()
            ->assertExactJson([
                'data' => [
                    'country_code' => 'YE',
                    'administrative_area' => 'إب',
                    'locality' => 'مديرية المشنة',
                    'district' => 'مديرية المشنة',
                    'street_address' => null,
                ],
            ]);

        Cache::forget('geocoding:nominatim:last_request_at');

        // Neighborhood fields without county/state_district/district must leave district null.
        $this->getJson('/api/v1/geocoding/reverse?lat=12.7855&lng=45.0187')
            ->assertOk()
            ->assertExactJson([
                'data' => [
                    'country_code' => 'YE',
                    'administrative_area' => 'عدن',
                    'locality' => 'عدن',
                    'district' => null,
                    'street_address' => null,
                ],
            ]);
    }
}
