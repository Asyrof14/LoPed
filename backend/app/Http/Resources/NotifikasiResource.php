<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @mixin \App\Models\Notifikasi
 */
class NotifikasiResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'tipe' => $this->tipe,
            'judul' => $this->judul,
            'pesan' => $this->pesan,
            'lomba_id' => $this->lomba_id,
            'pendaftaran_id' => $this->pendaftaran_id,
            'sudah_dibaca' => $this->dibaca_pada !== null,
            'dibaca_pada' => $this->dibaca_pada?->toISOString(),
            'tanggal' => $this->created_at?->format('d/m/Y'),
            'created_at' => $this->created_at?->toISOString(),
            'pengirim' => new UserResource($this->whenLoaded('pengirim')),
        ];
    }
}
