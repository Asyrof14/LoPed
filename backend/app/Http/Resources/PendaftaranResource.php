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
        $sertifikatUrl = $this->resolveSertifikatUrl();

        return [
            'id' => $this->id,
            'status' => $this->status,
            'catatan' => $this->catatan,
            'sertifikat_url' => $sertifikatUrl,
            'sertifikat' => $sertifikatUrl,
            'tanggal_daftar' => $this->created_at?->toISOString(),
            'user' => new UserResource($this->whenLoaded('user')),
            'peserta' => new UserResource($this->whenLoaded('user')),
            'lomba' => new LombaResource($this->whenLoaded('lomba')),
        ];
    }

    private function resolveSertifikatUrl(): ?string
    {
        if (! $this->sertifikat_url) {
            return null;
        }

        if (str_starts_with($this->sertifikat_url, 'http://') || str_starts_with($this->sertifikat_url, 'https://')) {
            return $this->sertifikat_url;
        }

        return url(Storage::url($this->sertifikat_url));
    }
}
