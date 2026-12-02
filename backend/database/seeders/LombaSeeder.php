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
        $penyelenggara1 = User::where('email', 'penyelenggara1@lomba.test')->firstOrFail();
        $penyelenggara2 = User::where('email', 'penyelenggara2@lomba.test')->firstOrFail();

        $akademik = Kategori::where('nama', 'Akademik')->firstOrFail();
        $nonAkademik = Kategori::where('nama', 'Non-Akademik')->firstOrFail();
        $teknologi = Kategori::where('nama', 'Teknologi & Informatika')->firstOrFail();
        $seni = Kategori::where('nama', 'Seni & Desain')->firstOrFail();
        $olahraga = Kategori::where('nama', 'Olahraga')->firstOrFail();

        $items = [
            [
                'user_id' => $penyelenggara1->id,
                'kategori_id' => $teknologi->id,
                'judul' => 'Hackathon Inovasi Kampus Nasional',
                'deskripsi' => 'Kompetisi pengembangan aplikasi solusi digital berbasis web dan seluler selama 48 jam.',
                'penyelenggara' => 'Himpunan Mahasiswa Informatika Nusantara',
                'tanggal_buka' => now()->subDays(5)->toDateString(),
                'tanggal_tutup' => now()->addDays(20)->toDateString(),
                'kuota' => 30,
                'status' => Lomba::STATUS_TERBIT,
            ],
            [
                'user_id' => $penyelenggara1->id,
                'kategori_id' => $akademik->id,
                'judul' => 'Olimpiade Karya Tulis Ilmiah Mahasiswa',
                'deskripsi' => 'Lomba penulisan karya ilmiah tingkat nasional bertema keberlanjutan dan energi hijau.',
                'penyelenggara' => 'Unit Kegiatan Riset Kampus A',
                'tanggal_buka' => now()->subDays(3)->toDateString(),
                'tanggal_tutup' => now()->addDays(15)->toDateString(),
                'kuota' => null,
                'status' => Lomba::STATUS_TERBIT,
            ],
            [
                'user_id' => $penyelenggara2->id,
                'kategori_id' => $seni->id,
                'judul' => 'Festival Desain Poster Edukasi',
                'deskripsi' => 'Kompetisi desain poster digital bertema literasi digital untuk mahasiswa dan pelajar.',
                'penyelenggara' => 'Komunitas Desain Kampus B',
                'tanggal_buka' => now()->subDays(25)->toDateString(),
                'tanggal_tutup' => now()->subDays(2)->toDateString(),
                'kuota' => 50,
                'status' => Lomba::STATUS_TERBIT,
            ],
            [
                'user_id' => $penyelenggara2->id,
                'kategori_id' => $nonAkademik->id,
                'judul' => 'Lomba Debat Bahasa Indonesia Terbuka',
                'deskripsi' => 'Kompetisi debat parlementer tingkat perguruan tinggi dengan topik kebijakan publik.',
                'penyelenggara' => 'Forum Debat Mahasiswa Regional',
                'tanggal_buka' => now()->subDays(2)->toDateString(),
                'tanggal_tutup' => now()->addDays(10)->toDateString(),
                'kuota' => 2,
                'status' => Lomba::STATUS_TERBIT,
            ],
            [
                'user_id' => $penyelenggara1->id,
                'kategori_id' => $olahraga->id,
                'judul' => 'Turnamen Catur Cepat Antar Mahasiswa',
                'deskripsi' => 'Turnamen catur cepat sistem Swiss tujuh babak untuk kategori putra dan putri.',
                'penyelenggara' => 'Unit Kegiatan Olahraga Kampus A',
                'tanggal_buka' => now()->addDays(1)->toDateString(),
                'tanggal_tutup' => now()->addDays(25)->toDateString(),
                'kuota' => 64,
                'status' => Lomba::STATUS_MENUNGGU_KURASI,
            ],
            [
                'user_id' => $penyelenggara2->id,
                'kategori_id' => $akademik->id,
                'judul' => 'Kompetisi Bisnis Plan Mahasiswa 2026',
                'deskripsi' => 'Rancangan rencana bisnis rintisan berbasis teknologi ramah lingkungan.',
                'penyelenggara' => 'Inkubator Bisnis Kampus B',
                'tanggal_buka' => now()->addDays(5)->toDateString(),
                'tanggal_tutup' => now()->addDays(30)->toDateString(),
                'kuota' => 40,
                'status' => Lomba::STATUS_DRAFT,
            ],
            [
                'user_id' => $penyelenggara2->id,
                'kategori_id' => $nonAkademik->id,
                'judul' => 'Lomba Fotografi Arsitektur Kota',
                'deskripsi' => 'Lomba fotografi tema ruang publik dan arsitektur perkotaan.',
                'penyelenggara' => 'Komunitas Lensa Kampus B',
                'tanggal_buka' => now()->subDays(1)->toDateString(),
                'tanggal_tutup' => now()->addDays(12)->toDateString(),
                'kuota' => 25,
                'status' => Lomba::STATUS_DITOLAK,
                'catatan_kurasi' => 'Deskripsi syarat dan ketentuan perlu dilengkapi.',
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
