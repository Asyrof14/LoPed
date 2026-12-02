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
            ['nama' => 'User 1', 'email' => 'user1@lomba.test'],
            ['nama' => 'User 2', 'email' => 'user2@lomba.test'],
            ['nama' => 'User 3', 'email' => 'user3@lomba.test'],
            ['nama' => 'User 4', 'email' => 'user4@lomba.test'],
        ];

        foreach ($users as $data) {
            User::updateOrCreate(
                ['email' => $data['email']],
                [
                    'nama' => $data['nama'],
                    'password' => $password,
                    'role' => User::ROLE_USER,
                ]
            );
        }
    }
}
