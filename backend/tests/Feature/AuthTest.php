<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Foundation\Testing\WithFaker;
use Tests\TestCase;

class AuthTest extends TestCase
{
    use RefreshDatabase, WithFaker;

    public function test_customer_can_register(): void
    {
        $response = $this->postJson('/api/auth/register', [
            'name' => 'عميل جديد',
            'email' => 'customer@test.com',
            'password' => 'password123',
            'password_confirmation' => 'password123',
            'phone' => '01012345678',
            'role' => 'customer',
        ]);

        $response->assertStatus(201)
            ->assertJsonStructure(['user', 'token', 'role'])
            ->assertJsonPath('role', 'customer');
    }

    public function test_vendor_can_register_and_wallet_is_created(): void
    {
        $response = $this->postJson('/api/auth/register', [
            'name' => 'تاجر جديد',
            'email' => 'vendor@test.com',
            'password' => 'password123',
            'password_confirmation' => 'password123',
            'phone' => '01012345679',
            'role' => 'vendor',
        ]);

        $response->assertStatus(201);

        $this->assertDatabaseHas('vendor_wallets', [
            'vendor_id' => $response->json('user.id'),
        ]);

        $this->assertEquals('pending', User::find($response->json('user.id'))->status);
    }

    public function test_user_can_login(): void
    {
        User::factory()->create([
            'email' => 'user@test.com',
            'password' => 'password123',
        ]);

        $response = $this->postJson('/api/auth/login', [
            'email' => 'user@test.com',
            'password' => 'password123',
        ]);

        $response->assertStatus(200)
            ->assertJsonStructure(['user', 'token', 'role']);
    }

    public function test_login_fails_with_invalid_credentials(): void
    {
        $response = $this->postJson('/api/auth/login', [
            'email' => 'wrong@test.com',
            'password' => 'wrongpassword',
        ]);

        $response->assertStatus(401)
            ->assertJsonPath('message', 'البريد الإلكتروني أو كلمة المرور غير صحيحة');
    }

    public function test_authenticated_user_can_access_me_endpoint(): void
    {
        $user = User::factory()->create();
        $token = $user->createToken('test')->plainTextToken;

        $response = $this->withHeader('Authorization', "Bearer {$token}")
            ->getJson('/api/auth/me');

        $response->assertStatus(200)
            ->assertJsonPath('user.email', $user->email);
    }

    public function test_duplicate_email_returns_error(): void
    {
        User::factory()->create(['email' => 'duplicate@test.com']);

        $response = $this->postJson('/api/auth/register', [
            'name' => 'Duplicate',
            'email' => 'duplicate@test.com',
            'password' => 'password123',
            'password_confirmation' => 'password123',
            'phone' => '01012345670',
            'role' => 'customer',
        ]);

        $response->assertStatus(422);
    }
}
