<?php

use App\Http\Controllers\Api\V1\AuthController;
use App\Http\Controllers\Api\V1\KategoriController;
use App\Http\Controllers\Api\V1\LombaController;
use App\Http\Controllers\Api\V1\NotifikasiController;
use App\Http\Controllers\Api\V1\PendaftaranController;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->group(function (): void {
    // Public auth endpoints (rate limited)
    Route::middleware('throttle:10,1')->group(function (): void {
        Route::post('/auth/login', [AuthController::class, 'login']);
        Route::post('/auth/register', [AuthController::class, 'register']);
    });

    // Protected endpoints (Sanctum + rate limit)
    Route::middleware(['auth:sanctum', 'throttle:60,1'])->group(function (): void {
        Route::post('/auth/logout', [AuthController::class, 'logout']);

        Route::get('/kategori', [KategoriController::class, 'index']);

        Route::get('/lomba', [LombaController::class, 'index']);
        Route::get('/lomba/{lomba}', [LombaController::class, 'show']);
        Route::post('/lomba', [LombaController::class, 'store']);
        Route::put('/lomba/{lomba}', [LombaController::class, 'update']);
        Route::delete('/lomba/{lomba}', [LombaController::class, 'destroy']);
        Route::patch('/lomba/{lomba}/kurasi', [LombaController::class, 'kurasi']);

        Route::post('/lomba/{lomba}/pendaftaran', [PendaftaranController::class, 'store']);
        Route::get('/lomba/{lomba}/pendaftaran', [PendaftaranController::class, 'byLomba']);
        Route::get('/pendaftaran', [PendaftaranController::class, 'index']);
        Route::post('/pendaftaran/{pendaftaran}/sertifikat', [PendaftaranController::class, 'uploadSertifikat']);
        Route::delete('/pendaftaran/{pendaftaran}', [PendaftaranController::class, 'destroy']);

        Route::get('/notifikasi', [NotifikasiController::class, 'index']);
        Route::patch('/notifikasi/baca-semua', [NotifikasiController::class, 'tandaiSemuaDibaca']);
        Route::patch('/notifikasi/{notifikasi}/baca', [NotifikasiController::class, 'tandaiDibaca']);
    });
});
