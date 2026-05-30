<?php

namespace Tests\Feature;

use App\Models\Item;
use App\Models\Order;
use App\Models\User;
use App\Models\VendorWallet;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Config;
use Tests\TestCase;

class PaymobWebhookTest extends TestCase
{
    use RefreshDatabase;

    public function test_webhook_processes_successful_payment(): void
    {
        Config::set('paymob.hmac_secret', 'test-hmac-secret');

        $vendor = User::factory()->create(['role' => 'vendor']);
        $customer = User::factory()->create(['role' => 'customer']);
        $item = Item::factory()->create(['vendor_id' => $vendor->id, 'price' => 200.00]);

        VendorWallet::create([
            'vendor_id' => $vendor->id,
            'balance' => 0,
            'pending_balance' => 0,
        ]);

        $order = Order::create([
            'customer_id' => $customer->id,
            'vendor_id' => $vendor->id,
            'total_price' => 200.00,
            'status' => 'pending',
        ]);

        $order->items()->create([
            'item_id' => $item->id,
            'quantity' => 1,
            'unit_price' => 200.00,
        ]);

        $payload = [
            'obj' => [
                'id' => 'txn_12345',
                'success' => true,
                'order' => ['id' => $order->id],
            ],
        ];

        $computedHmac = hash_hmac('sha512', json_encode($payload), 'test-hmac-secret');

        $response = $this->postJson('/api/orders/paymob-webhook', $payload, [
            'hmac' => $computedHmac,
        ]);

        $response->assertStatus(200);

        $this->assertDatabaseHas('orders', [
            'id' => $order->id,
            'status' => 'paid',
        ]);

        $this->assertDatabaseHas('payment_transactions', [
            'paymob_transaction_id' => 'txn_12345',
        ]);

        $wallet = VendorWallet::where('vendor_id', $vendor->id)->first();
        $this->assertEquals(180, (float) $wallet->pending_balance);
    }

    public function test_duplicate_webhook_is_idempotent(): void
    {
        Config::set('paymob.hmac_secret', 'test-hmac-secret');

        $vendor = User::factory()->create(['role' => 'vendor']);
        $customer = User::factory()->create(['role' => 'customer']);
        $item = Item::factory()->create(['vendor_id' => $vendor->id, 'price' => 200.00]);

        VendorWallet::create([
            'vendor_id' => $vendor->id,
            'balance' => 0,
            'pending_balance' => 0,
        ]);

        $order = Order::create([
            'customer_id' => $customer->id,
            'vendor_id' => $vendor->id,
            'total_price' => 200.00,
            'status' => 'pending',
        ]);

        $order->items()->create([
            'item_id' => $item->id,
            'quantity' => 1,
            'unit_price' => 200.00,
        ]);

        $payload = [
            'obj' => [
                'id' => 'txn_duplicate',
                'success' => true,
                'order' => ['id' => $order->id],
            ],
        ];

        $computedHmac = hash_hmac('sha512', json_encode($payload), 'test-hmac-secret');

        $this->postJson('/api/orders/paymob-webhook', $payload, ['hmac' => $computedHmac]);
        $response = $this->postJson('/api/orders/paymob-webhook', $payload, ['hmac' => $computedHmac]);

        $response->assertStatus(200);

        $this->assertDatabaseCount('payment_transactions', 1);

        $wallet = VendorWallet::where('vendor_id', $vendor->id)->first();
        $this->assertEquals(180, (float) $wallet->pending_balance);
    }

    public function test_webhook_with_invalid_hmac_is_rejected(): void
    {
        Config::set('paymob.hmac_secret', 'test-hmac-secret');

        $response = $this->postJson('/api/orders/paymob-webhook', [
            'obj' => ['id' => 'txn_bad', 'success' => true],
        ], [
            'hmac' => 'invalid-hmac-value',
        ]);

        $response->assertStatus(400);
    }
}
