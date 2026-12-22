<?php

/*
|--------------------------------------------------------------------------
| إعدادات خدمة استخراج العنوان - Geocoding Configuration
|--------------------------------------------------------------------------
|
| تُستخدم لاستدعاء Nominatim من الخادم فقط مع الالتزام بشروط OpenStreetMap:
| - User-Agent واضح مع بريد تواصل يُقرأ من الإعدادات.
| - حد طلب واحد في الثانية للتطبيق كله.
| - تخزين مؤقت للنتائج باستخدام Laravel Cache الموجود.
|
*/

$contactEmail = trim((string) env('GEOCODING_CONTACT_EMAIL', ''));
$explicitUserAgent = trim((string) env('GEOCODING_USER_AGENT', ''));

$userAgent = $explicitUserAgent !== ''
    ? $explicitUserAgent
    : ($contactEmail !== ''
        ? "TalbytkApp/1.0 ({$contactEmail})"
        : 'TalbytkApp/1.0');

return [
    'nominatim_url' => env(
        'GEOCODING_NOMINATIM_URL',
        'https://nominatim.openstreetmap.org/reverse',
    ),

    'contact_email' => $contactEmail !== '' ? $contactEmail : null,

    'user_agent' => $userAgent,

    'timeout_seconds' => (int) env('GEOCODING_TIMEOUT_SECONDS', 5),

    'cache_ttl_seconds' => (int) env('GEOCODING_CACHE_TTL_SECONDS', 2592000),

    'rate_limit_seconds' => (float) env('GEOCODING_RATE_LIMIT_SECONDS', 1.0),

    'rate_limit_lock_wait_seconds' => (int) env(
        'GEOCODING_RATE_LIMIT_LOCK_WAIT_SECONDS',
        2,
    ),

    'rate_limit_lock_ttl_seconds' => (int) env(
        'GEOCODING_RATE_LIMIT_LOCK_TTL_SECONDS',
        10,
    ),
];
