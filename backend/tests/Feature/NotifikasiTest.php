<?php

namespace Tests\Feature;

use App\Models\Lomba;
use App\Models\Notifikasi;
use App\Models\Pendaftaran;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class NotifikasiTest extends TestCase
{
    use RefreshDatabase;

    public function test_upload_sertifikat_otomatis_membuat_notifikasi_untuk_peserta(): void
    {
        Storage::fake('public');

        $penyelenggara = User::factory()->create(['nama' => 'Panitia Lomba']);
        $peserta = User::factory()->create(['nama' => 'Peserta Uji']);
        $lomba = Lomba::factory()->terbit()->create([
            'user_id' => $penyelenggara->id,
            'judul' => 'Lomba Inovasi Web',
        ]);
        $pendaftaran = Pendaftaran::factory()->create([
            'user_id' => $peserta->id,
            'lomba_id' => $lomba->id,
        ]);

        $png1x1 = base64_decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=');

        Sanctum::actingAs($penyelenggara);
        $this->post('/api/v1/pendaftaran/' . $pendaftaran->id . '/sertifikat', [
            'sertifikat' => UploadedFile::fake()->createWithContent('sertif.png', $png1x1),
        ], ['Accept' => 'application/json'])->assertStatus(200);

        $this->assertDatabaseHas('notifikasi', [
            'user_id' => $peserta->id,
            'pengirim_id' => $penyelenggara->id,
            'lomba_id' => $lomba->id,
            'pendaftaran_id' => $pendaftaran->id,
            'tipe' => Notifikasi::TIPE_SERTIFIKAT,
            'judul' => 'Panitia Lomba',
        ]);

        Sanctum::actingAs($peserta);
        $this->getJson('/api/v1/notifikasi')
            ->assertStatus(200)
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.unread_count', 1)
            ->assertJsonCount(1, 'data.items')
            ->assertJsonPath('data.items.0.lomba_id', $lomba->id)
            ->assertJsonPath('data.items.0.sudah_dibaca', false)
            ->assertJsonPath('data.items.0.pengirim.nama', 'Panitia Lomba');
    }

    public function test_peserta_dapat_menandai_notifikasi_dibaca_dan_orang_lain_ditolak_403(): void
    {
        $penyelenggara = User::factory()->create();
        $peserta = User::factory()->create();
        $orangLain = User::factory()->create();
        $lomba = Lomba::factory()->terbit()->create(['user_id' => $penyelenggara->id]);

        $notif = Notifikasi::create([
            'user_id' => $peserta->id,
            'pengirim_id' => $penyelenggara->id,
            'lomba_id' => $lomba->id,
            'tipe' => Notifikasi::TIPE_SERTIFIKAT,
            'judul' => $penyelenggara->nama,
            'pesan' => 'Mengirimkan sertifikat',
        ]);

        Sanctum::actingAs($orangLain);
        $this->patchJson('/api/v1/notifikasi/' . $notif->id . '/baca')
            ->assertStatus(403)
            ->assertJsonPath('code', 'FORBIDDEN');

        Sanctum::actingAs($peserta);
        $this->patchJson('/api/v1/notifikasi/' . $notif->id . '/baca')
            ->assertStatus(200)
            ->assertJsonPath('data.sudah_dibaca', true);

        $this->getJson('/api/v1/notifikasi')
            ->assertStatus(200)
            ->assertJsonPath('data.unread_count', 0);
    }

    public function test_peserta_dapat_menandai_semua_notifikasi_dibaca(): void
    {
        $penyelenggara = User::factory()->create();
        $peserta = User::factory()->create();
        $lomba = Lomba::factory()->terbit()->create(['user_id' => $penyelenggara->id]);

        for ($i = 0; $i < 2; $i++) {
            Notifikasi::create([
                'user_id' => $peserta->id,
                'pengirim_id' => $penyelenggara->id,
                'lomba_id' => $lomba->id,
                'tipe' => Notifikasi::TIPE_SERTIFIKAT,
                'judul' => $penyelenggara->nama,
                'pesan' => 'Mengirimkan sertifikat #' . ($i + 1),
            ]);
        }

        Sanctum::actingAs($peserta);
        $this->patchJson('/api/v1/notifikasi/baca-semua')
            ->assertStatus(200)
            ->assertJsonPath('success', true);

        $this->getJson('/api/v1/notifikasi')
            ->assertStatus(200)
            ->assertJsonPath('data.unread_count', 0);
    }
}
