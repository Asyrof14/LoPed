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
                'nama' => 'Pengguna Satu',
                'email' => 'user1@lomba.test',
            ],
            [
                'nama' => 'Pengguna Dua',
                'email' => 'user2@lomba.test',
            ],
            [
                'nama' => 'Pengguna Tiga',
                'email' => 'user3@lomba.test',
            ],
        ];

        foreach ($users as $data) {
            User::updateOrCreate(
                ['email' => $data['email']],
                [
                    'nama' => $data['nama'],
                    'password' => $password,
                ]
            );
        }
    }
}
