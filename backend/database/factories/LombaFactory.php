<?php

namespace Database\Factories;

use App\Models\Kategori;
use App\Models\Lomba;
use App\Models\User;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<Lomba>
 */
class LombaFactory extends Factory
{
    /**
     * Define the model's default state.
     *
     * @return array<string, mixed>
     */
    public function definition(): array
    {
        return [
            'user_id' => User::factory()->penyelenggara(),
            'kategori_id' => Kategori::factory(),
            'judul' => fake()->sentence(4),
            'deskripsi' => fake()->paragraph(3),
            'gambar' => null,
            'penyelenggara' => fake()->company(),
            'tanggal_buka' => now()->subDays(3)->toDateString(),
            'tanggal_tutup' => now()->addDays(14)->toDateString(),
            'kuota' => 50,
            'status' => Lomba::STATUS_TERBIT,
            'catatan_kurasi' => null,
        ];
    }

    public function draft(): static
    {
        return $this->state(fn (array $attributes) => [
            'status' => Lomba::STATUS_DRAFT,
        ]);
    }

    public function menungguKurasi(): static
    {
        return $this->state(fn (array $attributes) => [
            'status' => Lomba::STATUS_MENUNGGU_KURASI,
        ]);
    }

    public function terbit(): static
    {
        return $this->state(fn (array $attributes) => [
            'status' => Lomba::STATUS_TERBIT,
        ]);
    }

    public function ditolak(): static
    {
        return $this->state(fn (array $attributes) => [
            'status' => Lomba::STATUS_DITOLAK,
        ]);
    }

    public function ditutup(): static
    {
        return $this->state(fn (array $attributes) => [
            'tanggal_buka' => now()->subDays(20)->toDateString(),
            'tanggal_tutup' => now()->subDays(2)->toDateString(),
        ]);
    }
}
