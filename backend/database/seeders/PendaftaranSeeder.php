<?php

namespace Database\Seeders;

use App\Models\Lomba;
use App\Models\Pendaftaran;
use App\Models\User;
use Illuminate\Database\Seeder;

class PendaftaranSeeder extends Seeder
{
    public function run(): void
    {
        $peserta1 = User::where('email', 'peserta1@lomba.test')->firstOrFail();
        $peserta2 = User::where('email', 'peserta2@lomba.test')->firstOrFail();

        $hackathon = Lomba::where('judul', 'Hackathon Inovasi Kampus Nasional')->firstOrFail();
        $kti = Lomba::where('judul', 'Olimpiade Karya Tulis Ilmiah Mahasiswa')->firstOrFail();
        $debat = Lomba::where('judul', 'Lomba Debat Bahasa Indonesia Terbuka')->firstOrFail();

        $entries = [
            [
                'user_id' => $peserta1->id,
                'lomba_id' => $hackathon->id,
                'status' => Pendaftaran::STATUS_TERDAFTAR,
                'catatan' => 'Tim siap mengikuti hackathon kategori aplikasi seluler.',
            ],
            [
                'user_id' => $peserta2->id,
                'lomba_id' => $kti->id,
                'status' => Pendaftaran::STATUS_TERDAFTAR,
                'catatan' => 'Abstrak sudah disiapkan.',
            ],
            [
                'user_id' => $peserta1->id,
                'lomba_id' => $debat->id,
                'status' => Pendaftaran::STATUS_DIBATALKAN,
                'catatan' => 'Jadwal bentrok dengan kegiatan akademik.',
            ],
        ];

        foreach ($entries as $entry) {
            Pendaftaran::updateOrCreate(
                [
                    'user_id' => $entry['user_id'],
                    'lomba_id' => $entry['lomba_id'],
                ],
                [
                    'status' => $entry['status'],
                    'catatan' => $entry['catatan'],
                ]
            );
        }
    }
}
