<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;
use Illuminate\Support\Facades\Storage;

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
            'sertifikat' => $this->resolveSertifikatUrl(),
            'tanggal_daftar' => $this->created_at?->toISOString(),
            'peserta' => new UserResource($this->whenLoaded('user')),
            'lomba' => new LombaResource($this->whenLoaded('lomba')),
        ];
    }

    private function resolveSertifikatUrl(): ?string
    {
        if (! $this->sertifikat) {
            return null;
        }

        if (str_starts_with($this->sertifikat, 'http://') || str_starts_with($this->sertifikat, 'https://')) {
            return $this->sertifikat;
        }

        return url(Storage::url($this->sertifikat));
    }
}
