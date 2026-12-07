<?php

return [
    // Explicit deployment opt-in after migrations and secret configuration.
    'pin_api_enabled' => env('ATTENDANCE_PIN_API_ENABLED', false),
    'pin_pepper' => env('ATTENDANCE_PIN_PEPPER'),
];
