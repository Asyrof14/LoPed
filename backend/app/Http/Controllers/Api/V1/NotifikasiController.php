<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Resources\NotifikasiResource;
use App\Models\Notifikasi;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Gate;

class NotifikasiController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $user = $request->user();

        $items = Notifikasi::query()
            ->where('user_id', $user->id)
            ->with('pengirim')
            ->latest()
            ->limit(30)
            ->get();

        $unreadCount = Notifikasi::query()
            ->where('user_id', $user->id)
            ->whereNull('dibaca_pada')
            ->count();

        return ApiResponse::success([
            'unread_count' => $unreadCount,
            'items' => NotifikasiResource::collection($items),
        ], 'Daftar notifikasi berhasil diambil');
    }

    public function tandaiDibaca(Notifikasi $notifikasi): JsonResponse
    {
        Gate::authorize('update', $notifikasi);

        if ($notifikasi->dibaca_pada === null) {
            $notifikasi->update(['dibaca_pada' => now()]);
        }

        return ApiResponse::success(
            new NotifikasiResource($notifikasi->fresh()->load('pengirim')),
            'Notifikasi ditandai sudah dibaca'
        );
    }

    public function tandaiSemuaDibaca(Request $request): JsonResponse
    {
        Notifikasi::query()
            ->where('user_id', $request->user()->id)
            ->whereNull('dibaca_pada')
            ->update(['dibaca_pada' => now()]);

        return ApiResponse::success(null, 'Semua notifikasi ditandai sudah dibaca');
    }
}
