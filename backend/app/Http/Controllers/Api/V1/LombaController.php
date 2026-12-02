<?php

namespace App\Http\Controllers\Api\V1;

use App\Http\Controllers\Controller;
use App\Http\Requests\KurasiLombaRequest;
use App\Http\Requests\StoreLombaRequest;
use App\Http\Requests\UpdateLombaRequest;
use App\Http\Resources\LombaCollection;
use App\Http\Resources\LombaResource;
use App\Models\Lomba;
use App\Models\Pendaftaran;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Gate;
use Illuminate\Support\Facades\Storage;

class LombaController extends Controller
{
    public function index(Request $request): LombaCollection
    {
        Gate::authorize('viewAny', Lomba::class);

        $perPage = min(50, max(1, (int) $request->integer('per_page', 15)));
        $kategoriId = $request->filled('kategori_id') ? $request->integer('kategori_id') : null;

        $lomba = Lomba::query()
            ->visibleTo($request->user())
            ->search($request->query('q'))
            ->filterKategori($kategoriId)
            ->when($request->filled('status'), fn ($q) => $q->where('status', $request->query('status')))
            ->with(['kategori', 'pemosting'])
            ->withCount([
                'pendaftaran as pendaftar_aktif_count' => fn ($q) => $q->where('status', Pendaftaran::STATUS_TERDAFTAR),
            ])
            ->latest()
            ->paginate($perPage);

        return new LombaCollection($lomba, 'Daftar lomba berhasil diambil');
    }

    public function show(Lomba $lomba): JsonResponse
    {
        Gate::authorize('view', $lomba);

        return ApiResponse::success(
            new LombaResource($this->loadDetail($lomba)),
            'Detail lomba berhasil diambil'
        );
    }

    public function store(StoreLombaRequest $request): JsonResponse
    {
        Gate::authorize('create', Lomba::class);

        $user = $request->user();
        $data = $request->validated();

        $gambarPath = null;
        if ($request->hasFile('gambar')) {
            $gambarPath = $request->file('gambar')->store('posters', 'public');
        }

        $requestedStatus = $data['status'] ?? Lomba::STATUS_MENUNGGU_KURASI;
        $status = $user->isAdmin()
            ? $requestedStatus
            : (in_array($requestedStatus, [Lomba::STATUS_DRAFT, Lomba::STATUS_MENUNGGU_KURASI], true)
                ? $requestedStatus
                : Lomba::STATUS_MENUNGGU_KURASI);

        $lomba = Lomba::create([
            'user_id' => $user->id,
            'kategori_id' => $data['kategori_id'],
            'judul' => $data['judul'],
            'deskripsi' => $data['deskripsi'],
            'gambar' => $gambarPath,
            'penyelenggara' => $data['penyelenggara'] ?? $user->nama,
            'tanggal_buka' => $data['tanggal_buka'],
            'tanggal_tutup' => $data['tanggal_tutup'],
            'kuota' => $data['kuota'] ?? null,
            'status' => $status,
        ]);

        return ApiResponse::success(
            new LombaResource($this->loadDetail($lomba)),
            'Lomba berhasil dibuat',
            201
        );
    }

    public function update(UpdateLombaRequest $request, Lomba $lomba): JsonResponse
    {
        Gate::authorize('update', $lomba);

        $user = $request->user();
        $data = $request->validated();

        if ($request->hasFile('gambar')) {
            $this->deleteLocalPoster($lomba->gambar);
            $data['gambar'] = $request->file('gambar')->store('posters', 'public');
        }

        if (isset($data['status']) && ! $user->isAdmin()) {
            $data['status'] = in_array($data['status'], [Lomba::STATUS_DRAFT, Lomba::STATUS_MENUNGGU_KURASI], true)
                ? $data['status']
                : $lomba->status;
        }

        $lomba->update($data);

        return ApiResponse::success(
            new LombaResource($this->loadDetail($lomba->fresh())),
            'Lomba berhasil diperbarui'
        );
    }

    public function destroy(Lomba $lomba): JsonResponse
    {
        Gate::authorize('delete', $lomba);

        $this->deleteLocalPoster($lomba->gambar);
        $lomba->delete();

        return ApiResponse::success(null, 'Lomba berhasil dihapus');
    }

    public function kurasi(KurasiLombaRequest $request, Lomba $lomba): JsonResponse
    {
        Gate::authorize('kurasi', $lomba);

        $data = $request->validated();

        $lomba->update([
            'status' => $data['status'],
            'catatan_kurasi' => $data['catatan'] ?? null,
        ]);

        return ApiResponse::success(
            new LombaResource($this->loadDetail($lomba->fresh())),
            'Kurasi lomba berhasil disimpan'
        );
    }

    private function loadDetail(Lomba $lomba): Lomba
    {
        return $lomba->load(['kategori', 'pemosting'])->loadCount([
            'pendaftaran as pendaftar_aktif_count' => fn ($q) => $q->where('status', Pendaftaran::STATUS_TERDAFTAR),
        ]);
    }

    private function deleteLocalPoster(?string $path): void
    {
        if (! $path || str_starts_with($path, 'http://') || str_starts_with($path, 'https://')) {
            return;
        }

        Storage::disk('public')->delete($path);
    }
}
