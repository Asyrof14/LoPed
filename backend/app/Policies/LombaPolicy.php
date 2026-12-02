<?php

namespace App\Policies;

use App\Models\Lomba;
use App\Models\User;

class LombaPolicy
{
    public function viewAny(User $user): bool
    {
        return true;
    }

    public function view(User $user, Lomba $lomba): bool
    {
        if ($user->isAdmin()) {
            return true;
        }

        if ($lomba->status === Lomba::STATUS_TERBIT) {
            return true;
        }

        return $user->isPenyelenggara() && $lomba->user_id === $user->id;
    }

    public function create(User $user): bool
    {
        return $user->isAdmin() || $user->isPenyelenggara();
    }

    public function update(User $user, Lomba $lomba): bool
    {
        if ($user->isAdmin()) {
            return true;
        }

        return $user->isPenyelenggara() && $lomba->user_id === $user->id;
    }

    public function delete(User $user, Lomba $lomba): bool
    {
        if ($user->isAdmin()) {
            return true;
        }

        return $user->isPenyelenggara() && $lomba->user_id === $user->id;
    }

    public function kurasi(User $user, Lomba $lomba): bool
    {
        return $user->isAdmin();
    }
}
