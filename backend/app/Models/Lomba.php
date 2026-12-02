<?php

namespace App\Models;

use Database\Factories\LombaFactory;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\BelongsToMany;
use Illuminate\Database\Eloquent\Relations\HasMany;
use Illuminate\Support\Facades\DB;

class Lomba extends Model
{
    /** @use HasFactory<LombaFactory> */
    use HasFactory;

    protected $table = 'lomba';

    public const STATUS_DRAFT = 'draft';
    public const STATUS_MENUNGGU_KURASI = 'menunggu_kurasi';
    public const STATUS_TERBIT = 'terbit';
    public const STATUS_DITOLAK = 'ditolak';

    public const STATUSES = [
        self::STATUS_DRAFT,
        self::STATUS_MENUNGGU_KURASI,
        self::STATUS_TERBIT,
        self::STATUS_DITOLAK,
    ];

    /**
     * @var list<string>
     */
    protected $fillable = [
        'user_id',
        'kategori_id',
        'judul',
        'deskripsi',
        'gambar',
        'penyelenggara',
        'tanggal_buka',
        'tanggal_tutup',
        'kuota',
        'status',
        'catatan_kurasi',
    ];

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'tanggal_buka' => 'date',
            'tanggal_tutup' => 'date',
            'kuota' => 'integer',
        ];
    }

    public function pemosting(): BelongsTo
    {
        return $this->belongsTo(User::class, 'user_id');
    }

    public function kategori(): BelongsTo
    {
        return $this->belongsTo(Kategori::class, 'kategori_id');
    }

    public function pendaftaran(): HasMany
    {
        return $this->hasMany(Pendaftaran::class, 'lomba_id');
    }

    public function peserta(): BelongsToMany
    {
        return $this->belongsToMany(User::class, 'pendaftaran', 'lomba_id', 'user_id')
            ->withPivot(['status', 'catatan'])
            ->withTimestamps();
    }

    /**
     * Filter lomba visibility based on authenticated user role.
     */
    public function scopeVisibleTo(Builder $query, User $user): Builder
    {
        if ($user->isAdmin()) {
            return $query;
        }

        if ($user->isPenyelenggara()) {
            return $query->where(function (Builder $q) use ($user) {
                $q->where('status', self::STATUS_TERBIT)
                    ->orWhere('user_id', $user->id);
            });
        }

        return $query->where('status', self::STATUS_TERBIT);
    }

    /**
     * Search lomba by keyword across judul and deskripsi using ILIKE on PostgreSQL.
     */
    public function scopeSearch(Builder $query, ?string $keyword): Builder
    {
        $keyword = $keyword !== null ? trim($keyword) : '';
        if ($keyword === '') {
            return $query;
        }

        $operator = DB::connection()->getDriverName() === 'pgsql' ? 'ilike' : 'like';
        $pattern = '%' . $keyword . '%';

        return $query->where(function (Builder $q) use ($operator, $pattern) {
            $q->where('judul', $operator, $pattern)
                ->orWhere('deskripsi', $operator, $pattern);
        });
    }

    public function scopeFilterKategori(Builder $query, ?int $kategoriId): Builder
    {
        return $query->when($kategoriId, fn (Builder $q) => $q->where('kategori_id', $kategoriId));
    }

    public function sisaKuota(): ?int
    {
        if ($this->kuota === null) {
            return null;
        }

        $aktif = $this->pendaftar_aktif_count ?? $this->pendaftaran()
            ->where('status', Pendaftaran::STATUS_TERDAFTAR)
            ->count();

        return max(0, $this->kuota - (int) $aktif);
    }
}
