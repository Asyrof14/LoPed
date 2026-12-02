<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\StorePendaftaranRequest;
use App\Http\Resources\PendaftaranResource;
use App\Models\Lomba;
use App\Models\Pendaftaran;
use App\Services\PendaftaranService;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Gate;

class PendaftaranController extends Controller
{
    public function __construct(
        private readonly PendaftaranService $pendaftaranService,
    ) {
    }

    public function index(Request $request): JsonResponse
    {
        Gate::authorize('viewAny', Pendaftaran::class);

        $user = $request->user();

        $query = Pendaftaran::query()
            ->with([
                'user',
                'lomba' => fn ($q) => $q->with(['kategori', 'pemosting'])->withCount([
                    'pendaftaran as pendaftar_aktif_count' => fn ($p) => $p->where('status', Pendaftaran::STATUS_TERDAFTAR),
                ]),
            ])
            ->when($request->filled('lomba_id'), fn ($q) => $q->where('lomba_id', $request->integer('lomba_id')))
            ->latest();

        if ($user->isPeserta()) {
            $query->where('user_id', $user->id);
        } elseif ($user->isPenyelenggara()) {
            $query->whereHas('lomba', fn ($q) => $q->where('user_id', $user->id));
        }

        return ApiResponse::success(
            PendaftaranResource::collection($query->get()),
            'Daftar pendaftaran berhasil diambil'
        );
    }

    public function store(StorePendaftaranRequest $request, Lomba $lomba): JsonResponse
    {
        Gate::authorize('create', Pendaftaran::class);

        $pendaftaran = $this->pendaftaranService->daftar(
            $request->user(),
            $lomba,
            $request->validated('catatan')
        );

        return ApiResponse::success(
            new PendaftaranResource($pendaftaran),
            'Pendaftaran lomba berhasil',
            201
        );
    }

    public function destroy(Pendaftaran $pendaftaran): JsonResponse
    {
        Gate::authorize('delete', $pendaftaran);

        $updated = $this->pendaftaranService->batalkan($pendaftaran);

        return ApiResponse::success(
            new PendaftaranResource($updated),
            'Pendaftaran berhasil dibatalkan'
        );
    }
}
