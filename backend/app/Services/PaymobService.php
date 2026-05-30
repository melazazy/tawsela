<?php

namespace App\Services;

use App\Models\Order;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;

class PaymobService
{
    private ?string $apiKey;
    private ?string $integrationId;
    private ?string $iframeId;

    public function __construct()
    {
        $this->apiKey = config('paymob.api_key');
        $this->integrationId = config('paymob.integration_id');
        $this->iframeId = config('paymob.iframe_id');
    }

    public function isConfigured(): bool
    {
        return !empty($this->apiKey) && !empty($this->integrationId) && !empty($this->iframeId);
    }

    public function authenticate(): ?string
    {
        if (!$this->apiKey) {
            Log::warning('Paymob API key not configured');
            return null;
        }

        $response = Http::post('https://accept.paymob.com/api/auth/tokens', [
            'api_key' => $this->apiKey,
        ]);

        if ($response->successful()) {
            return $response->json('token');
        }

        Log::error('Paymob authentication failed', [
            'status' => $response->status(),
            'body' => $response->body(),
        ]);

        return null;
    }

    public function createPaymentIntent(Order $order): ?string
    {
        if (!$this->isConfigured()) {
            return null;
        }

        $authToken = $this->authenticate();
        if (!$authToken) {
            return null;
        }

        $items = $order->items()->with('item')->get()->map(function ($orderItem) {
            return [
                'name' => $orderItem->item->title,
                'amount_cents' => (int) ($orderItem->unit_price * 100),
                'quantity' => $orderItem->quantity,
            ];
        })->toArray();

        $orderResponse = Http::withToken($authToken)
            ->post('https://accept.paymob.com/api/ecommerce/orders', [
                'delivery_needed' => 'false',
                'amount_cents' => (int) ($order->total_price * 100),
                'currency' => $order->currency,
                'items' => $items,
            ]);

        if (!$orderResponse->successful()) {
            Log::error('Paymob order creation failed', [
                'status' => $orderResponse->status(),
                'body' => $orderResponse->body(),
            ]);
            return null;
        }

        $paymobOrderId = $orderResponse->json('id');

        $paymentKeyResponse = Http::withToken($authToken)
            ->post('https://accept.paymob.com/api/acceptance/payment_keys', [
                'amount_cents' => (int) ($order->total_price * 100),
                'currency' => $order->currency,
                'order_id' => $paymobOrderId,
                'billing_data' => [
                    'first_name' => $order->customer->name,
                    'last_name' => '',
                    'email' => $order->customer->email,
                    'phone_number' => $order->customer->phone,
                    'country' => 'EG',
                    'city' => 'Cairo',
                    'street' => 'N/A',
                    'building' => 'N/A',
                    'floor' => 'N/A',
                    'apartment' => 'N/A',
                ],
                'integration_id' => $this->integrationId,
                'lock_order_when_paid' => true,
            ]);

        if (!$paymentKeyResponse->successful()) {
            Log::error('Paymob payment key creation failed', [
                'status' => $paymentKeyResponse->status(),
                'body' => $paymentKeyResponse->body(),
            ]);
            return null;
        }

        $paymentToken = $paymentKeyResponse->json('token');

        return "https://accept.paymob.com/api/acceptance/iframes/{$this->iframeId}?payment_token={$paymentToken}";
    }
}
