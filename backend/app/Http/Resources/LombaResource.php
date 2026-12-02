<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;
use Illuminate\Support\Facades\Storage;

/**
 * @mixin \App\Models\Lomba
 */
class LombaResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'judul' => $this->judul,
            'deskripsi' => $this->deskripsi,
            'gambar' => $this->resolveGambarUrl(),
            'penyelenggara' => $this->penyelenggara,
            'tanggal_buka' => $this->tanggal_buka?->toDateString(),
            'tanggal_tutup' => $this->tanggal_tutup?->toDateString(),
            'kuota' => $this->kuota,
            'sisa_kuota' => $this->sisaKuota(),
            'status' => $this->status,
            'catatan_kurasi' => $this->catatan_kurasi,
            'kategori' => new KategoriResource($this->whenLoaded('kategori')),
            'pemosting' => new UserResource($this->whenLoaded('pemosting')),
            'created_at' => $this->created_at?->toISOString(),
            'updated_at' => $this->updated_at?->toISOString(),
        ];
    }

    private function resolveGambarUrl(): ?string
    {
        if (! $this->gambar) {
            return null;
        }

        if (str_starts_with($this->gambar, 'http://') || str_starts_with($this->gambar, 'https://')) {
            return $this->gambar;
        }

        return url(Storage::url($this->gambar));
    }
}
