<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::create('lomba', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained('users')->restrictOnDelete();
            $table->foreignId('kategori_id')->constrained('kategori')->restrictOnDelete();
            $table->string('judul', 200);
            $table->text('deskripsi');
            $table->string('gambar', 255)->nullable();
            $table->string('penyelenggara', 150);
            $table->date('tanggal_buka');
            $table->date('tanggal_tutup');
            $table->integer('kuota')->nullable();
            $table->string('status', 20)->default('menunggu_kurasi');
            $table->text('catatan_kurasi')->nullable();
            $table->timestamps();

            $table->index(['status', 'tanggal_tutup']);
            $table->index('kategori_id');
            $table->index('user_id');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('lomba');
    }
};
