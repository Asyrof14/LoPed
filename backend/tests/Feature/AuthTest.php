<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class AuthTest extends TestCase
{
    use RefreshDatabase;

    public function test_login_dengan_kredensial_benar_mengembalikan_token(): void
    {
        $user = User::factory()->create([
            'email' => 'user1@lomba.test',
            'password' => 'password123',
        ]);

        $response = $this->postJson('/api/v1/auth/login', [
            'email' => $user->email,
            'password' => 'password123',
        ]);

        $response->assertStatus(200)
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.token_type', 'Bearer')
            ->assertJsonPath('data.user.id', $user->id)
            ->assertJsonPath('data.user.email', $user->email)
            ->assertJsonPath('data.user.role', User::ROLE_USER)
            ->assertJsonStructure([
                'success',
                'message',
                'data' => [
                    'token',
                    'token_type',
                    'user' => ['id', 'nama', 'email', 'role'],
                ],
            ]);

        $this->assertArrayNotHasKey('password', $response->json('data.user'));
    }

    public function test_login_dengan_input_tidak_valid_mengembalikan_422(): void
    {
        $response = $this->postJson('/api/v1/auth/login', [
            'email' => '',
            'password' => 'password123',
        ]);

        $response->assertStatus(422)
            ->assertJsonPath('success', false)
            ->assertJsonPath('code', 'VALIDATION_ERROR')
            ->assertJsonStructure([
                'success',
                'code',
                'message',
                'errors' => ['email'],
            ]);
    }

    public function test_login_dengan_kata_sandi_salah_mengembalikan_401(): void
    {
        $user = User::factory()->create([
            'email' => 'user1@lomba.test',
            'password' => 'password123',
        ]);

        $response = $this->postJson('/api/v1/auth/login', [
            'email' => $user->email,
            'password' => 'salah-banget',
        ]);

        $response->assertStatus(401)
            ->assertJsonPath('success', false)
            ->assertJsonPath('code', 'UNAUTHENTICATED');
    }

    public function test_register_pengguna_baru_berhasil(): void
    {
        $response = $this->postJson('/api/v1/auth/register', [
            'nama' => 'Pengguna Baru',
            'email' => 'baru@lomba.test',
            'password' => 'password123',
            'password_confirmation' => 'password123',
        ]);

        $response->assertStatus(201)
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.user.email', 'baru@lomba.test')
            ->assertJsonPath('data.user.role', User::ROLE_USER)
            ->assertJsonStructure(['success', 'message', 'data' => ['token', 'user']]);

        $this->assertDatabaseHas('users', [
            'email' => 'baru@lomba.test',
            'role' => User::ROLE_USER,
        ]);
    }

    public function test_logout_menghapus_token(): void
    {
        $user = User::factory()->create();
        $token = $user->createToken('auth_token')->plainTextToken;

        $this->assertDatabaseCount('personal_access_tokens', 1);

        $response = $this->withHeader('Authorization', 'Bearer ' . $token)
            ->postJson('/api/v1/auth/logout');

        $response->assertStatus(200)
            ->assertJsonPath('success', true);

        $this->assertDatabaseCount('personal_access_tokens', 0);
    }
}
