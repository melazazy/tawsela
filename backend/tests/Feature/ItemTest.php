<?php

namespace Tests\Feature;

use App\Models\Category;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Foundation\Testing\WithFaker;
use Tests\TestCase;

class ItemTest extends TestCase
{
    use RefreshDatabase, WithFaker;

    public function test_any_user_can_browse_items(): void
    {
        $customer = User::factory()->create(['role' => 'customer']);
        $token = $customer->createToken('test')->plainTextToken;

        $response = $this->withHeader('Authorization', "Bearer {$token}")
            ->getJson('/api/items');

        $response->assertStatus(200)
            ->assertJsonStructure(['data']);
    }

    public function test_vendor_can_create_item(): void
    {
        $vendor = User::factory()->create([
            'role' => 'vendor',
            'status' => 'active',
        ]);
        $token = $vendor->createToken('test')->plainTextToken;
        $category = Category::factory()->create();

        $response = $this->withHeader('Authorization', "Bearer {$token}")
            ->postJson('/api/items', [
                'title' => 'منتج تجريبي',
                'description' => 'وصف المنتج',
                'price' => 150.00,
                'item_type' => 'product',
                'category_id' => $category->id,
            ]);

        $response->assertStatus(201)
            ->assertJsonPath('data.title', 'منتج تجريبي');
    }

    public function test_customer_cannot_create_item(): void
    {
        $customer = User::factory()->create(['role' => 'customer']);
        $token = $customer->createToken('test')->plainTextToken;

        $response = $this->withHeader('Authorization', "Bearer {$token}")
            ->postJson('/api/items', [
                'title' => 'منتج',
                'price' => 100,
                'item_type' => 'product',
            ]);

        $response->assertStatus(403);
    }

    public function test_items_can_be_filtered_by_category(): void
    {
        $customer = User::factory()->create(['role' => 'customer']);
        $token = $customer->createToken('test')->plainTextToken;
        $category = Category::factory()->create();

        $response = $this->withHeader('Authorization', "Bearer {$token}")
            ->getJson('/api/items?category_id=' . $category->id);

        $response->assertStatus(200);
    }

    public function test_items_can_be_searched(): void
    {
        $customer = User::factory()->create(['role' => 'customer']);
        $token = $customer->createToken('test')->plainTextToken;

        $response = $this->withHeader('Authorization', "Bearer {$token}")
            ->getJson('/api/items?search=سماعات');

        $response->assertStatus(200);
    }
}
