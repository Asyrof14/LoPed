<?php

namespace Database\Seeders;

use App\Models\Kategori;
use Illuminate\Database\Seeder;

class KategoriSeeder extends Seeder
{
    public function run(): void
    {
        $categories = [
            'Akademik',
            'Non-Akademik',
            'Teknologi & Informatika',
            'Seni & Desain',
            'Olahraga',
        ];

        foreach ($categories as $nama) {
            Kategori::firstOrCreate(['nama' => $nama]);
        }
    }
}
