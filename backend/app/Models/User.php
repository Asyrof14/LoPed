<?php

namespace App\Models;

use Database\Factories\UserFactory;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    /** @use HasFactory<UserFactory> */
    use HasApiTokens, HasFactory, Notifiable;

    public const ROLE_ADMIN = 'admin';
    public const ROLE_PENYELENGGARA = 'penyelenggara';
    public const ROLE_PESERTA = 'peserta';

    public const ROLES = [
        self::ROLE_ADMIN,
        self::ROLE_PENYELENGGARA,
        self::ROLE_PESERTA,
    ];

    /**
     * @var list<string>
     */
    protected $fillable = [
        'nama',
        'email',
        'password',
        'role',
    ];

    /**
     * @var list<string>
     */
    protected $hidden = [
        'password',
    ];

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'password' => 'hashed',
        ];
    }

    public function lomba(): HasMany
    {
        return $this->hasMany(Lomba::class, 'user_id');
    }

    public function pendaftaran(): HasMany
    {
        return $this->hasMany(Pendaftaran::class, 'user_id');
    }

    public function lombaDiikuti(): BelongsToMany
    {
        return $this->belongsToMany(Lomba::class, 'pendaftaran', 'user_id', 'lomba_id')
            ->withPivot(['status', 'catatan'])
            ->withTimestamps();
    }

    public function isAdmin(): bool
    {
        return $this->role === self::ROLE_ADMIN;
    }

    public function isPenyelenggara(): bool
    {
        return $this->role === self::ROLE_PENYELENGGARA;
    }

    public function isPeserta(): bool
    {
        return $this->role === self::ROLE_PESERTA;
    }
}
