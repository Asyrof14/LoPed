<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class UserSeeder extends Seeder
{
    public function run(): void
    {
        $password = Hash::make('password123');

        $users = [
            [
                'nama' => 'Admin Kurator',
                'email' => 'admin@lomba.test',
                'role' => User::ROLE_ADMIN,
            ],
            [
                'nama' => 'Penyelenggara Satu',
                'email' => 'penyelenggara1@lomba.test',
                'role' => User::ROLE_PENYELENGGARA,
            ],
            [
                'nama' => 'Penyelenggara Dua',
                'email' => 'penyelenggara2@lomba.test',
                'role' => User::ROLE_PENYELENGGARA,
            ],
            [
                'nama' => 'Peserta Satu',
                'email' => 'peserta1@lomba.test',
                'role' => User::ROLE_PESERTA,
            ],
            [
                'nama' => 'Peserta Dua',
                'email' => 'peserta2@lomba.test',
                'role' => User::ROLE_PESERTA,
            ],
            [
                'nama' => 'Peserta Tiga',
                'email' => 'peserta3@lomba.test',
                'role' => User::ROLE_PESERTA,
            ],
        ];

        foreach ($users as $data) {
            User::updateOrCreate(
                ['email' => $data['email']],
                [
                    'nama' => $data['nama'],
                    'password' => $password,
                    'role' => $data['role'],
                ]
            );
        }
    }
}
