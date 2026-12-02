<?php

namespace Database\Factories;

use App\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;
use Illuminate\Support\Facades\Hash;

/**
 * @extends Factory<User>
 */
class UserFactory extends Factory
{
    /**
     * The current password being used by the factory.
     */
    protected static ?string $password;

    /**
     * Define the model's default state.
     *
     * @return array<string, mixed>
     */
    public function definition(): array
    {
        return [
            'nama' => fake()->name(),
            'email' => fake()->unique()->safeEmail(),
            'password' => static::$password ??= Hash::make('password123'),
            'role' => User::ROLE_PESERTA,
        ];
    }

    public function admin(): static
    {
        return $this->state(fn (array $attributes) => [
            'role' => User::ROLE_ADMIN,
        ]);
    }

    public function penyelenggara(): static
    {
        return $this->state(fn (array $attributes) => [
            'role' => User::ROLE_PENYELENGGARA,
        ]);
    }

    public function peserta(): static
    {
        return $this->state(fn (array $attributes) => [
            'role' => User::ROLE_PESERTA,
        ]);
    }
}
