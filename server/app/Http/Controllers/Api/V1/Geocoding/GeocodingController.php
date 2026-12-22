<?php

/*
|--------------------------------------------------------------------------
| Geocoding API Controller
|--------------------------------------------------------------------------
|
| Endpoints:
| GET /api/v1/geocoding/reverse?lat=&lng=
|
*/

namespace App\Http\Controllers\Api\V1\Geocoding;

use App\Http\Controllers\Controller;
use App\Http\Requests\Api\V1\Geocoding\ReverseGeocodeRequest;
use App\Services\Geocoding\ReverseGeocodingService;
use Dedoc\Scramble\Attributes\Response as OpenApiResponse;
use Illuminate\Http\JsonResponse;
use RuntimeException;

class GeocodingController extends Controller
{
    public function __construct(
        private readonly ReverseGeocodingService $geocodingService,
    ) {}

    /**
     * استخراج العنوان من الإحداثيات (Reverse Geocoding).
     *
     * مسار عام بحد طلبات لكل IP، يستخدم Nominatim من الخادم مع حد طلب واحد
     * في الثانية للتطبيق كله وتخزين مؤقت للنتائج.
     *
     * @response array{data: array{country_code: string|null, administrative_area: string|null, locality: string|null, district: string|null, street_address: string|null}}
     */
    #[OpenApiResponse(429, 'The geocoding service is temporarily busy.', type: "array{message: string, code: 'GEOCODING_BUSY'}")]
    #[OpenApiResponse(503, 'The geocoding service is unavailable.', type: "array{message: string, code: 'GEOCODING_UNAVAILABLE'}")]
    public function reverse(ReverseGeocodeRequest $request): JsonResponse
    {
        $validated = $request->validated();

        try {
            $address = $this->geocodingService->reverse(
                (float) $validated['lat'],
                (float) $validated['lng'],
            );
        } catch (RuntimeException $exception) {
            if ($exception->getCode() === 429) {
                return response()->json([
                    'message' => $exception->getMessage(),
                    'code' => ReverseGeocodingService::ERROR_BUSY,
                ], 429)->header('Retry-After', '1');
            }

            return response()->json([
                'message' => $exception->getMessage(),
                'code' => ReverseGeocodingService::ERROR_UNAVAILABLE,
            ], 503);
        }

        return response()->json([
            'data' => $address,
        ]);
    }
}
