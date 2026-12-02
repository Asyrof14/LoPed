<?php

namespace Database\Seeders;

use App\Models\Kategori;
use App\Models\Lomba;
use App\Models\User;
use Illuminate\Database\Seeder;

class LombaSeeder extends Seeder
{
    public function run(): void
    {
        $user1 = User::where('email', 'user1@lomba.test')->firstOrFail();
        $user2 = User::where('email', 'user2@lomba.test')->firstOrFail();

        $akademik = Kategori::where('nama', 'Akademik')->firstOrFail();
        $nonAkademik = Kategori::where('nama', 'Non-Akademik')->firstOrFail();

        $items = [
            [
                'user_id' => $user1->id,
                'kategori_id' => $akademik->id,
                'judul' => 'Lomba Karya Tulis Ilmiah',
                'deskripsi' => 'Lomba menulis karya ilmiah tingkat mahasiswa.',
                'penyelenggara' => 'Himpunan Mahasiswa A',
                'tanggal_buka' => now()->subDays(5)->toDateString(),
                'tanggal_tutup' => now()->addDays(20)->toDateString(),
                'kuota' => 50,
                'status' => Lomba::STATUS_TERBIT,
            ],
            [
                'user_id' => $user1->id,
                'kategori_id' => $akademik->id,
                'judul' => 'Kompetisi Pemrograman',
                'deskripsi' => 'Kompetisi algoritma dan pemrograman tim.',
                'penyelenggara' => 'Himpunan Mahasiswa A',
                'tanggal_buka' => now()->subDays(2)->toDateString(),
                'tanggal_tutup' => now()->addDays(30)->toDateString(),
                'kuota' => 2,
                'status' => Lomba::STATUS_TERBIT,
            ],
            [
                'user_id' => $user2->id,
                'kategori_id' => $nonAkademik->id,
                'judul' => 'Lomba Desain Poster',
                'deskripsi' => 'Lomba desain poster bertema lingkungan.',
                'penyelenggara' => 'UKM Seni B',
                'tanggal_buka' => now()->subDays(10)->toDateString(),
                'tanggal_tutup' => now()->addDays(10)->toDateString(),
                'kuota' => null,
                'status' => Lomba::STATUS_TERBIT,
            ],
            [
                'user_id' => $user2->id,
                'kategori_id' => $nonAkademik->id,
                'judul' => 'Turnamen Futsal Antarprodi',
                'deskripsi' => 'Turnamen futsal antarprogram studi.',
                'penyelenggara' => 'UKM Olahraga C',
                'tanggal_buka' => now()->subDays(30)->toDateString(),
                'tanggal_tutup' => now()->subDays(3)->toDateString(),
                'kuota' => 16,
                'status' => Lomba::STATUS_TERBIT,
            ],
            [
                'user_id' => $user1->id,
                'kategori_id' => $akademik->id,
                'judul' => 'Debat Bahasa Indonesia',
                'deskripsi' => 'Lomba debat tingkat kampus.',
                'penyelenggara' => 'Himpunan Mahasiswa A',
                'tanggal_buka' => now()->addDays(5)->toDateString(),
                'tanggal_tutup' => now()->addDays(25)->toDateString(),
                'kuota' => 20,
                'status' => Lomba::STATUS_DRAFT,
            ],
            [
                'user_id' => $user2->id,
                'kategori_id' => $nonAkademik->id,
                'judul' => 'Festival Musik Kampus',
                'deskripsi' => 'Festival musik akustik.',
                'penyelenggara' => 'UKM Seni B',
                'tanggal_buka' => now()->subDays(20)->toDateString(),
                'tanggal_tutup' => now()->subDays(1)->toDateString(),
                'kuota' => null,
                'status' => Lomba::STATUS_DITUTUP,
            ],
        ];

        foreach ($items as $item) {
            Lomba::updateOrCreate(
                ['judul' => $item['judul']],
                $item
            );
        }
    }
}
