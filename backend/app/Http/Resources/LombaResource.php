<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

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
            'gambar' => $this->resolveGambarUrls(),
            'penyelenggara' => $this->penyelenggara,
            'tanggal_buka'  => $this->tanggal_buka?->format('Y-m-d H:i'),
            'tanggal_tutup' => $this->tanggal_tutup?->format('Y-m-d H:i'),
            'kuota' => $this->kuota,
            'sisa_kuota' => $this->sisaKuota(),
            'status' => $this->status,
            'kategori' => new KategoriResource($this->whenLoaded('kategori')),
            'pemosting' => new UserResource($this->whenLoaded('pemosting')),
            'created_at' => $this->created_at?->toISOString(),
            'updated_at' => $this->updated_at?->toISOString(),
        ];
    }

    /**
     * @return array<int, string>
     */
    private function resolveGambarUrls(): array
    {
        if (! $this->gambar) {
            return [];
        }

        $list = is_array($this->gambar) ? $this->gambar : [$this->gambar];

        return collect($list)
            ->filter(fn ($item) => is_string($item) && $item !== '')
            ->map(function (string $item) {
                if (str_starts_with($item, 'http://') || str_starts_with($item, 'https://')) {
                    return $item;
                }

                return asset('storage/' . $item);
            })
            ->values()
            ->all();
    }
}