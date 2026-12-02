<?php

namespace Database\Factories;

use App\Models\Lomba;
use App\Models\Pendaftaran;
use App\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<Pendaftaran>
 */
class PendaftaranFactory extends Factory
{
    /**
     * Define the model's default state.
     *
     * @return array<string, mixed>
     */
    public function definition(): array
    {
        return [
            'user_id' => User::factory()->peserta(),
            'lomba_id' => Lomba::factory(),
            'status' => Pendaftaran::STATUS_TERDAFTAR,
            'catatan' => fake()->optional()->sentence(),
        ];
    }

    public function dibatalkan(): static
    {
        return $this->state(fn (array $attributes) => [
            'status' => Pendaftaran::STATUS_DIBATALKAN,
        ]);
    }
}
