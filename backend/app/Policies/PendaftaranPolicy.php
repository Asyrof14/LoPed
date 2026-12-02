<?php

namespace App\Policies;

use App\Models\Pendaftaran;
use App\Models\User;

class PendaftaranPolicy
{
    public function viewAny(User $user): bool
    {
        return true;
    }

    public function view(User $user, Pendaftaran $pendaftaran): bool
    {
        if ($user->isAdmin()) {
            return true;
        }

        if ($user->isPenyelenggara()) {
            $pendaftaran->loadMissing('lomba');

            return $pendaftaran->lomba?->user_id === $user->id;
        }

        return $user->isPeserta() && $pendaftaran->user_id === $user->id;
    }

    public function create(User $user): bool
    {
        return $user->isPeserta();
    }

    public function delete(User $user, Pendaftaran $pendaftaran): bool
    {
        if ($user->isAdmin()) {
            return true;
        }

        return $user->isPeserta() && $pendaftaran->user_id === $user->id;
    }
}
