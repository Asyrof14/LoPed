<?php

namespace App\Models;

use Database\Factories\KategoriFactory;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Kategori extends Model
{
    /** @use HasFactory<KategoriFactory> */
    use HasFactory;

    protected $table = 'kategori';

    /**
     * @var list<string>
     */
    protected $fillable = [
        'nama',
    ];

    public function lomba(): HasMany
    {
        return $this->hasMany(Lomba::class, 'kategori_id');
    }
}
