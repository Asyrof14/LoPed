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
        $user2 = User::where('email', 'user2@lomba.test')->firstOrFail();
        $user3 = User::where('email', 'user3@lomba.test')->firstOrFail();
        $user4 = User::where('email', 'user4@lomba.test')->firstOrFail();

        $kti = Lomba::where('judul', 'Lomba Karya Tulis Ilmiah')->firstOrFail();
        $pemrograman = Lomba::where('judul', 'Kompetisi Pemrograman')->firstOrFail();

        $entries = [
            [
                'user_id' => $user3->id,
                'lomba_id' => $kti->id,
                'status' => Pendaftaran::STATUS_TERDAFTAR,
                'catatan' => 'Individu',
            ],
            [
                'user_id' => $user4->id,
                'lomba_id' => $kti->id,
                'status' => Pendaftaran::STATUS_TERDAFTAR,
                'catatan' => null,
            ],
            [
                'user_id' => $user2->id,
                'lomba_id' => $pemrograman->id,
                'status' => Pendaftaran::STATUS_TERDAFTAR,
                'catatan' => 'Tim A',
            ],
            [
                'user_id' => $user3->id,
                'lomba_id' => $pemrograman->id,
                'status' => Pendaftaran::STATUS_TERDAFTAR,
                'catatan' => 'Tim B',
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
