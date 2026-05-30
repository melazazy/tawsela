<?php

namespace Tests\Feature;

use App\Models\Item;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Foundation\Testing\WithFaker;
use Tests\TestCase;

class OrderTest extends TestCase
{
    use RefreshDatabase, WithFaker;

    public function test_customer_can_create_order(): void
    {
        $vendor = User::factory()->create(['role' => 'vendor', 'status' => 'active']);
        $customer = User::factory()->create(['role' => 'customer']);
        $item = Item::factory()->create([
            'vendor_id' => $vendor->id,
            'price' => 100.00,
            'is_available' => true,
        ]);

        $token = $customer->createToken('test')->plainTextToken;

        $response = $this->withHeader('Authorization', "Bearer {$token}")
            ->postJson('/api/orders', [
                'vendor_id' => $vendor->id,
                'items' => [
                    ['item_id' => $item->id, 'quantity' => 2],
                ],
            ]);

        $response->assertStatus(201)
            ->assertJsonStructure(['data']);
    }

    public function test_customer_can_view_their_orders(): void
    {
        $customer = User::factory()->create(['role' => 'customer']);
        $token = $customer->createToken('test')->plainTextToken;

        $response = $this->withHeader('Authorization', "Bearer {$token}")
            ->getJson('/api/orders');

        $response->assertStatus(200);
    }

    public function test_vendor_can_view_their_orders(): void
    {
        $vendor = User::factory()->create(['role' => 'vendor']);
        $token = $vendor->createToken('test')->plainTextToken;

        $response = $this->withHeader('Authorization', "Bearer {$token}")
            ->getJson('/api/orders');

        $response->assertStatus(200);
    }

    public function test_vendor_cannot_create_order(): void
    {
        $vendor = User::factory()->create(['role' => 'vendor']);
        $token = $vendor->createToken('test')->plainTextToken;

        $response = $this->withHeader('Authorization', "Bearer {$token}")
            ->postJson('/api/orders', [
                'vendor_id' => $vendor->id,
                'items' => [],
            ]);

        $response->assertStatus(422);
    }

    public function test_completing_order_transfers_funds(): void
    {
        $vendor = User::factory()->create(['role' => 'vendor']);
        $customer = User::factory()->create(['role' => 'customer']);
        $item = Item::factory()->create([
            'vendor_id' => $vendor->id,
            'price' => 200.00,
            'is_available' => true,
        ]);

        \App\Models\VendorWallet::create([
            'vendor_id' => $vendor->id,
            'balance' => 0,
            'pending_balance' => 180,
        ]);

        $order = \App\Models\Order::create([
            'customer_id' => $customer->id,
            'vendor_id' => $vendor->id,
            'total_price' => 200.00,
            'status' => 'paid',
        ]);

        $order->items()->create([
            'item_id' => $item->id,
            'quantity' => 1,
            'unit_price' => 200.00,
        ]);

        $token = $customer->createToken('test')->plainTextToken;

        $response = $this->withHeader('Authorization', "Bearer {$token}")
            ->postJson("/api/orders/{$order->id}/complete");

        $response->assertStatus(200);

        $wallet = \App\Models\VendorWallet::where('vendor_id', $vendor->id)->first();
        $this->assertEquals(180, $wallet->balance);
        $this->assertEquals(0, $wallet->pending_balance);
    }
}
