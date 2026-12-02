<?php

use App\Http\Controllers\Api\V1\AuthController;
use App\Http\Controllers\Api\V1\KategoriController;
use App\Http\Controllers\Api\V1\LombaController;
use App\Http\Controllers\Api\V1\PendaftaranController;
use Illuminate\Support\Facades\Route;

Route::prefix('v1')->group(function (): void {
    // Public auth endpoints
    Route::post('/auth/login', [AuthController::class, 'login']);
    Route::post('/auth/register', [AuthController::class, 'register']);

    // Protected endpoints (Sanctum)
    Route::middleware('auth:sanctum')->group(function (): void {
        Route::post('/auth/logout', [AuthController::class, 'logout']);

        Route::get('/kategori', [KategoriController::class, 'index']);

        Route::get('/lomba', [LombaController::class, 'index']);
        Route::get('/lomba/{lomba}', [LombaController::class, 'show']);
        Route::post('/lomba', [LombaController::class, 'store']);
        Route::put('/lomba/{lomba}', [LombaController::class, 'update']);
        Route::delete('/lomba/{lomba}', [LombaController::class, 'destroy']);
        Route::patch('/lomba/{lomba}/kurasi', [LombaController::class, 'kurasi']);

        Route::post('/lomba/{lomba}/pendaftaran', [PendaftaranController::class, 'store']);
        Route::get('/pendaftaran', [PendaftaranController::class, 'index']);
        Route::delete('/pendaftaran/{pendaftaran}', [PendaftaranController::class, 'destroy']);
    });
});
