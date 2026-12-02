<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\ResourceCollection;

class LombaCollection extends ResourceCollection
{
    public $collects = LombaResource::class;

    public function __construct(mixed $resource, private readonly string $message = 'Daftar lomba berhasil diambil')
    {
        parent::__construct($resource);
    }

    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        return [
            'data' => $this->collection,
        ];
    }

    /**
     * @return array<string, mixed>
     */
    public function with(Request $request): array
    {
        return [
            'success' => true,
            'message' => $this->message,
        ];
    }
}
