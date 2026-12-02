<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @mixin \App\Models\Pendaftaran
 */
class PendaftaranResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'status' => $this->status,
            'catatan' => $this->catatan,
            'tanggal_daftar' => $this->created_at?->toISOString(),
            'peserta' => new UserResource($this->whenLoaded('user')),
            'lomba' => new LombaResource($this->whenLoaded('lomba')),
        ];
    }
}
