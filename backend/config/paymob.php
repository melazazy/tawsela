<?php

return [
    'api_key' => env('PAYMOB_API_KEY'),
    'hmac_secret' => env('PAYMOB_HMAC_SECRET'),
    'integration_id' => env('PAYMOB_INTEGRATION_ID'),
    'iframe_id' => env('PAYMOB_IFRAME_ID'),
    'currency' => env('PAYMOB_CURRENCY', 'EGP'),
    'commission_rate' => env('PLATFORM_COMMISSION_RATE', 0.10),
];
