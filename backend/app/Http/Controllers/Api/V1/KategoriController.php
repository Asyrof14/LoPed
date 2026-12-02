<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\KategoriResource;
use App\Models\Kategori;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;

class KategoriController extends Controller
{
    public function index(): JsonResponse
    {
        $kategori = Kategori::orderBy('nama')->get();

        return ApiResponse::success(
            KategoriResource::collection($kategori),
            'Daftar kategori berhasil diambil'
        );
    }
}
