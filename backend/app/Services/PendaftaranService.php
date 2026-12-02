<?php

namespace App\Services;

use App\Exceptions\BusinessException;
use App\Models\Lomba;
use App\Models\Pendaftaran;
use App\Models\User;
use Illuminate\Support\Facades\DB;

class PendaftaranService
{
    /**
     * Register a participant to a competition inside a database transaction with row locking.
     */
    public function daftar(User $user, Lomba $lomba, ?string $catatan = null): Pendaftaran
    {
        return DB::transaction(function () use ($user, $lomba, $catatan): Pendaftaran {
            $lockedLomba = Lomba::whereKey($lomba->id)->lockForUpdate()->firstOrFail();

            if ($lockedLomba->status === Lomba::STATUS_DITUTUP) {
                throw new BusinessException(
                    'PENDAFTARAN_DITUTUP',
                    'Pendaftaran lomba sudah ditutup.'
                );
            }

            if ($lockedLomba->status !== Lomba::STATUS_TERBIT) {
                throw new BusinessException(
                    'LOMBA_TIDAK_TERSEDIA',
                    'Lomba belum terbit atau tidak tersedia untuk pendaftaran.'
                );
            }

            $today = now()->startOfDay();
            $buka = $lockedLomba->tanggal_buka->copy()->startOfDay();
            $tutup = $lockedLomba->tanggal_tutup->copy()->startOfDay();

            if ($today->lt($buka) || $today->gt($tutup)) {
                throw new BusinessException(
                    'PENDAFTARAN_DITUTUP',
                    'Pendaftaran lomba sudah ditutup atau belum dibuka.'
                );
            }

            $existing = Pendaftaran::where('user_id', $user->id)
                ->where('lomba_id', $lockedLomba->id)
                ->first();

            if ($existing && $existing->status === Pendaftaran::STATUS_TERDAFTAR) {
                throw new BusinessException(
                    'PENDAFTARAN_GANDA',
                    'Anda sudah terdaftar pada lomba ini.'
                );
            }

            if ($lockedLomba->kuota !== null) {
                $jumlahAktif = Pendaftaran::where('lomba_id', $lockedLomba->id)
                    ->where('status', Pendaftaran::STATUS_TERDAFTAR)
                    ->count();

                if ($jumlahAktif >= $lockedLomba->kuota) {
                    throw new BusinessException(
                        'KUOTA_PENUH',
                        'Kuota pendaftaran lomba sudah penuh.'
                    );
                }
            }

            if ($existing) {
                $existing->update([
                    'status' => Pendaftaran::STATUS_TERDAFTAR,
                    'catatan' => $catatan,
                ]);
                $pendaftaran = $existing->fresh();
            } else {
                $pendaftaran = Pendaftaran::create([
                    'user_id' => $user->id,
                    'lomba_id' => $lockedLomba->id,
                    'status' => Pendaftaran::STATUS_TERDAFTAR,
                    'catatan' => $catatan,
                ]);
            }

            return $this->loadRelations($pendaftaran);
        });
    }

    /**
     * Cancel an active registration inside a database transaction.
     */
    public function batalkan(Pendaftaran $pendaftaran): Pendaftaran
    {
        return DB::transaction(function () use ($pendaftaran): Pendaftaran {
            $locked = Pendaftaran::whereKey($pendaftaran->id)->lockForUpdate()->firstOrFail();

            if ($locked->status === Pendaftaran::STATUS_DIBATALKAN) {
                throw new BusinessException(
                    'PENDAFTARAN_SUDAH_DIBATALKAN',
                    'Pendaftaran ini sudah dibatalkan sebelumnya.'
                );
            }

            $locked->update([
                'status' => Pendaftaran::STATUS_DIBATALKAN,
            ]);

            return $this->loadRelations($locked->fresh());
        });
    }

    private function loadRelations(Pendaftaran $pendaftaran): Pendaftaran
    {
        return $pendaftaran->load([
            'user',
            'lomba' => fn ($q) => $q->with(['kategori', 'pemosting'])->withCount([
                'pendaftaran as pendaftar_aktif_count' => fn ($p) => $p->where('status', Pendaftaran::STATUS_TERDAFTAR),
            ]),
        ]);
    }
}
