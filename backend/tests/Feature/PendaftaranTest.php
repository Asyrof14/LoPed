<?php

namespace Tests\Feature;

use App\Models\Lomba;
use App\Models\Pendaftaran;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class PendaftaranTest extends TestCase
{
    use RefreshDatabase;

    public function test_pengguna_dapat_mendaftar_ke_lomba_terbit(): void
    {
        $user = User::factory()->create();
        $lomba = Lomba::factory()->terbit()->create(['kuota' => 10]);

        Sanctum::actingAs($user);

        $response = $this->postJson('/api/v1/lomba/' . $lomba->id . '/pendaftaran', [
            'catatan' => 'Siap berpartisipasi.',
        ]);

        $response->assertStatus(201)
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.status', Pendaftaran::STATUS_TERDAFTAR)
            ->assertJsonPath('data.catatan', 'Siap berpartisipasi.')
            ->assertJsonPath('data.lomba.sisa_kuota', 9);

        $this->assertDatabaseHas('pendaftaran', [
            'user_id' => $user->id,
            'lomba_id' => $lomba->id,
            'status' => Pendaftaran::STATUS_TERDAFTAR,
        ]);
    }

    public function test_pengguna_mendaftar_dua_kali_ke_lomba_sama_mengembalikan_409(): void
    {
        $user = User::factory()->create();
        $lomba = Lomba::factory()->terbit()->create(['kuota' => 10]);

        Pendaftaran::factory()->create([
            'user_id' => $user->id,
            'lomba_id' => $lomba->id,
            'status' => Pendaftaran::STATUS_TERDAFTAR,
        ]);

        Sanctum::actingAs($user);

        $response = $this->postJson('/api/v1/lomba/' . $lomba->id . '/pendaftaran');

        $response->assertStatus(409)
            ->assertJsonPath('success', false)
            ->assertJsonPath('code', 'PENDAFTARAN_GANDA');
    }

    public function test_pengguna_mendaftar_ke_lomba_yang_sudah_tutup_mengembalikan_409(): void
    {
        $user = User::factory()->create();
        $lomba = Lomba::factory()->terbit()->ditutup()->create();

        Sanctum::actingAs($user);

        $response = $this->postJson('/api/v1/lomba/' . $lomba->id . '/pendaftaran');

        $response->assertStatus(409)
            ->assertJsonPath('success', false)
            ->assertJsonPath('code', 'PENDAFTARAN_DITUTUP');
    }

    public function test_pengguna_mendaftar_ke_lomba_dengan_kuota_penuh_mengembalikan_409(): void
    {
        $user1 = User::factory()->create();
        $user2 = User::factory()->create();
        $lomba = Lomba::factory()->terbit()->create(['kuota' => 1]);

        Pendaftaran::factory()->create([
            'user_id' => $user1->id,
            'lomba_id' => $lomba->id,
            'status' => Pendaftaran::STATUS_TERDAFTAR,
        ]);

        Sanctum::actingAs($user2);

        $response = $this->postJson('/api/v1/lomba/' . $lomba->id . '/pendaftaran');

        $response->assertStatus(409)
            ->assertJsonPath('success', false)
            ->assertJsonPath('code', 'KUOTA_PENUH');
    }

    public function test_pengguna_mendaftar_ke_lomba_belum_terbit_mengembalikan_409(): void
    {
        $user = User::factory()->create();
        $lomba = Lomba::factory()->draft()->create();

        Sanctum::actingAs($user);

        $response = $this->postJson('/api/v1/lomba/' . $lomba->id . '/pendaftaran');

        $response->assertStatus(409)
            ->assertJsonPath('success', false)
            ->assertJsonPath('code', 'LOMBA_TIDAK_TERSEDIA');
    }

    public function test_pengguna_mendaftar_ke_lomba_berstatus_ditutup_mengembalikan_409(): void
    {
        $user = User::factory()->create();
        $lomba = Lomba::factory()->statusDitutup()->create();

        Sanctum::actingAs($user);

        $response = $this->postJson('/api/v1/lomba/' . $lomba->id . '/pendaftaran');

        $response->assertStatus(409)
            ->assertJsonPath('success', false)
            ->assertJsonPath('code', 'PENDAFTARAN_DITUTUP');
    }

    public function test_pengguna_melihat_dan_membatalkan_pendaftaran_milik_sendiri(): void
    {
        $user = User::factory()->create();
        $pendaftaran = Pendaftaran::factory()->create([
            'user_id' => $user->id,
            'status' => Pendaftaran::STATUS_TERDAFTAR,
        ]);

        Sanctum::actingAs($user);

        $this->getJson('/api/v1/pendaftaran')
            ->assertStatus(200)
            ->assertJsonPath('success', true)
            ->assertJsonCount(1, 'data');

        $this->deleteJson('/api/v1/pendaftaran/' . $pendaftaran->id)
            ->assertStatus(200)
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.status', Pendaftaran::STATUS_DIBATALKAN);

        $this->assertDatabaseHas('pendaftaran', [
            'id' => $pendaftaran->id,
            'status' => Pendaftaran::STATUS_DIBATALKAN,
        ]);
    }

    public function test_pengguna_tidak_dapat_membatalkan_pendaftaran_milik_pengguna_lain(): void
    {
        $pemilik = User::factory()->create();
        $penggunaLain = User::factory()->create();
        $pendaftaran = Pendaftaran::factory()->create([
            'user_id' => $pemilik->id,
            'status' => Pendaftaran::STATUS_TERDAFTAR,
        ]);

        Sanctum::actingAs($penggunaLain);

        $this->deleteJson('/api/v1/pendaftaran/' . $pendaftaran->id)
            ->assertStatus(403)
            ->assertJsonPath('code', 'FORBIDDEN');
    }

    public function test_pengguna_dapat_mendaftar_ulang_setelah_membatalkan(): void
    {
        $user = User::factory()->create();
        $lomba = Lomba::factory()->terbit()->create(['kuota' => 5]);

        Pendaftaran::factory()->dibatalkan()->create([
            'user_id' => $user->id,
            'lomba_id' => $lomba->id,
        ]);

        Sanctum::actingAs($user);

        $this->postJson('/api/v1/lomba/' . $lomba->id . '/pendaftaran', [
            'catatan' => 'Daftar ulang.',
        ])->assertStatus(201)
            ->assertJsonPath('data.status', Pendaftaran::STATUS_TERDAFTAR)
            ->assertJsonPath('data.catatan', 'Daftar ulang.');
    }

    public function test_pembuat_lomba_dapat_melihat_pendaftar_lombanya_dengan_filter_lomba_id(): void
    {
        $pembuatA = User::factory()->create();
        $pembuatB = User::factory()->create();

        $lombaA = Lomba::factory()->terbit()->create(['user_id' => $pembuatA->id]);
        $lombaB = Lomba::factory()->terbit()->create(['user_id' => $pembuatB->id]);

        $pendaftaranA = Pendaftaran::factory()->create(['lomba_id' => $lombaA->id]);
        Pendaftaran::factory()->create(['lomba_id' => $lombaB->id]);

        Sanctum::actingAs($pembuatA);

        $this->getJson('/api/v1/pendaftaran?lomba_id=' . $lombaA->id)
            ->assertStatus(200)
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.id', $pendaftaranA->id);

        $this->getJson('/api/v1/pendaftaran?lomba_id=' . $lombaB->id)
            ->assertStatus(200)
            ->assertJsonCount(0, 'data');
    }

    public function test_pembuat_lomba_dapat_melihat_daftar_peserta_lombanya(): void
    {
        $pembuat = User::factory()->create();
        $orangLain = User::factory()->create();
        $lomba = Lomba::factory()->terbit()->create(['user_id' => $pembuat->id]);

        $peserta1 = Pendaftaran::factory()->create(['lomba_id' => $lomba->id]);
        $peserta2 = Pendaftaran::factory()->create(['lomba_id' => $lomba->id]);

        Sanctum::actingAs($orangLain);
        $this->getJson('/api/v1/lomba/' . $lomba->id . '/pendaftaran')
            ->assertStatus(403)
            ->assertJsonPath('code', 'FORBIDDEN');

        Sanctum::actingAs($pembuat);
        $this->getJson('/api/v1/lomba/' . $lomba->id . '/pendaftaran')
            ->assertStatus(200)
            ->assertJsonCount(2, 'data')
            ->assertJsonPath('data.0.id', $peserta1->id)
            ->assertJsonPath('data.0.user.id', $peserta1->user_id)
            ->assertJsonPath('data.0.peserta.id', $peserta1->user_id)
            ->assertJsonPath('data.1.id', $peserta2->id)
            ->assertJsonPath('data.1.user.id', $peserta2->user_id);
    }

    public function test_pembuat_lomba_dapat_mengunggah_sertifikat_peserta(): void
    {
        Storage::fake('public');

        $pembuat = User::factory()->create();
        $orangLain = User::factory()->create();
        $lomba = Lomba::factory()->terbit()->create(['user_id' => $pembuat->id]);
        $pendaftaran = Pendaftaran::factory()->create(['lomba_id' => $lomba->id]);

        $png1x1 = base64_decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=');

        Sanctum::actingAs($orangLain);
        $this->post('/api/v1/pendaftaran/' . $pendaftaran->id . '/sertifikat', [
            'sertifikat' => UploadedFile::fake()->createWithContent('cert.png', $png1x1),
        ], ['Accept' => 'application/json'])
            ->assertStatus(403)
            ->assertJsonPath('code', 'FORBIDDEN');

        Sanctum::actingAs($pembuat);
        $response = $this->post('/api/v1/pendaftaran/' . $pendaftaran->id . '/sertifikat', [
            'sertifikat' => UploadedFile::fake()->createWithContent('cert.png', $png1x1),
        ], ['Accept' => 'application/json']);

        $response->assertStatus(200)
            ->assertJsonPath('success', true);

        $pendaftaran->refresh();
        $this->assertNotNull($pendaftaran->sertifikat_url);
        Storage::disk('public')->assertExists($pendaftaran->sertifikat_url);
        $this->assertStringContainsString('/storage/', (string) $response->json('data.sertifikat_url'));
        $this->assertStringContainsString('/storage/', (string) $response->json('data.sertifikat'));
    }

    public function test_pembuat_lomba_dapat_mengirim_sertifikat_url_dan_validasi_422(): void
    {
        $pembuat = User::factory()->create();
        $lomba = Lomba::factory()->terbit()->create(['user_id' => $pembuat->id]);
        $pendaftaran = Pendaftaran::factory()->create(['lomba_id' => $lomba->id]);

        Sanctum::actingAs($pembuat);

        $this->postJson('/api/v1/pendaftaran/' . $pendaftaran->id . '/sertifikat', [
            'sertifikat_url' => 'bukan-url',
        ])->assertStatus(422)
            ->assertJsonPath('code', 'VALIDATION_ERROR')
            ->assertJsonStructure(['errors' => ['sertifikat_url']]);

        $url = 'https://res.cloudinary.com/demo/image/upload/sertif.pdf';

        $this->postJson('/api/v1/pendaftaran/' . $pendaftaran->id . '/sertifikat', [
            'sertifikat_url' => $url,
        ])->assertStatus(200)
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.sertifikat_url', $url)
            ->assertJsonPath('data.sertifikat', $url)
            ->assertJsonPath('data.user.id', $pendaftaran->user_id);

        $this->assertDatabaseHas('pendaftaran', [
            'id' => $pendaftaran->id,
            'sertifikat_url' => $url,
        ]);
    }
}
