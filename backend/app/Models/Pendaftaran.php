<?php

namespace App\Models;

use Database\Factories\PendaftaranFactory;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class Pendaftaran extends Model
{
    /** @use HasFactory<PendaftaranFactory> */
    use HasFactory;

    protected $table = 'pendaftaran';

    public const STATUS_TERDAFTAR = 'terdaftar';
    public const STATUS_DIBATALKAN = 'dibatalkan';

    public const STATUSES = [
        self::STATUS_TERDAFTAR,
        self::STATUS_DIBATALKAN,
    ];

    /**
     * @var list<string>
     */
    protected $fillable = [
        'user_id',
        'lomba_id',
        'status',
        'catatan',
        'sertifikat_url',
    ];

    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class, 'user_id');
    }

    public function lomba(): BelongsTo
    {
        return $this->belongsTo(Lomba::class, 'lomba_id');
    }
}
