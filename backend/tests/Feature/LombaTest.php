<?php

namespace Tests\Feature;

use App\Models\Kategori;
use App\Models\Lomba;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class LombaTest extends TestCase
{
    use RefreshDatabase;

    public function test_akses_daftar_lomba_tanpa_token_mengembalikan_401(): void
    {
        $response = $this->getJson('/api/v1/lomba');

        $response->assertStatus(401)
            ->assertJsonPath('success', false)
            ->assertJsonPath('code', 'UNAUTHENTICATED');
    }

    public function test_peserta_mencoba_membuat_lomba_mengembalikan_403(): void
    {
        $peserta = User::factory()->peserta()->create();
        $kategori = Kategori::factory()->create();

        Sanctum::actingAs($peserta);

        $response = $this->postJson('/api/v1/lomba', [
            'judul' => 'Lomba Tidak Sah',
            'deskripsi' => 'Deskripsi lomba',
            'kategori_id' => $kategori->id,
            'tanggal_buka' => now()->toDateString(),
            'tanggal_tutup' => now()->addDays(7)->toDateString(),
        ]);

        $response->assertStatus(403)
            ->assertJsonPath('success', false)
            ->assertJsonPath('code', 'FORBIDDEN');
    }

    public function test_penyelenggara_membuat_lomba_dengan_data_valid_mengembalikan_201(): void
    {
        $penyelenggara = User::factory()->penyelenggara()->create();
        $kategori = Kategori::factory()->create(['nama' => 'Akademik']);

        Sanctum::actingAs($penyelenggara);

        $response = $this->postJson('/api/v1/lomba', [
            'judul' => 'Hackathon Kampus 2026',
            'deskripsi' => 'Kompetisi inovasi digital mahasiswa.',
            'kategori_id' => $kategori->id,
            'penyelenggara' => 'BEM Fakultas Teknik',
            'tanggal_buka' => now()->toDateString(),
            'tanggal_tutup' => now()->addDays(14)->toDateString(),
            'kuota' => 40,
        ]);

        $response->assertStatus(201)
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.judul', 'Hackathon Kampus 2026')
            ->assertJsonPath('data.status', Lomba::STATUS_MENUNGGU_KURASI)
            ->assertJsonPath('data.sisa_kuota', 40)
            ->assertJsonPath('data.kategori.nama', 'Akademik')
            ->assertJsonPath('data.pemosting.id', $penyelenggara->id);

        $this->assertDatabaseHas('lomba', [
            'judul' => 'Hackathon Kampus 2026',
            'user_id' => $penyelenggara->id,
            'status' => Lomba::STATUS_MENUNGGU_KURASI,
        ]);
    }

    public function test_membuat_lomba_dengan_judul_kosong_mengembalikan_422(): void
    {
        $penyelenggara = User::factory()->penyelenggara()->create();
        $kategori = Kategori::factory()->create();

        Sanctum::actingAs($penyelenggara);

        $response = $this->postJson('/api/v1/lomba', [
            'judul' => '',
            'deskripsi' => 'Deskripsi valid',
            'kategori_id' => $kategori->id,
            'tanggal_buka' => now()->toDateString(),
            'tanggal_tutup' => now()->addDays(5)->toDateString(),
        ]);

        $response->assertStatus(422)
            ->assertJsonPath('success', false)
            ->assertJsonPath('code', 'VALIDATION_ERROR')
            ->assertJsonStructure(['success', 'code', 'message', 'errors' => ['judul']]);
    }

    public function test_membuat_lomba_dengan_tanggal_tutup_sebelum_tanggal_buka_mengembalikan_422(): void
    {
        $penyelenggara = User::factory()->penyelenggara()->create();
        $kategori = Kategori::factory()->create();

        Sanctum::actingAs($penyelenggara);

        $response = $this->postJson('/api/v1/lomba', [
            'judul' => 'Lomba Tanggal Terbalik',
            'deskripsi' => 'Deskripsi valid',
            'kategori_id' => $kategori->id,
            'tanggal_buka' => now()->addDays(5)->toDateString(),
            'tanggal_tutup' => now()->addDays(1)->toDateString(),
        ]);

        $response->assertStatus(422)
            ->assertJsonPath('code', 'VALIDATION_ERROR')
            ->assertJsonStructure(['errors' => ['tanggal_tutup']]);
    }

    public function test_mengambil_lomba_dengan_id_tidak_ada_mengembalikan_404(): void
    {
        $peserta = User::factory()->peserta()->create();
        Sanctum::actingAs($peserta);

        $response = $this->getJson('/api/v1/lomba/999999');

        $response->assertStatus(404)
            ->assertJsonPath('success', false)
            ->assertJsonPath('code', 'NOT_FOUND');
    }

    public function test_peserta_melihat_daftar_lomba_hanya_status_terbit(): void
    {
        $peserta = User::factory()->peserta()->create();
        $kategori = Kategori::factory()->create();

        Lomba::factory()->terbit()->create([
            'kategori_id' => $kategori->id,
            'judul' => 'Lomba Terbit Satu',
        ]);
        Lomba::factory()->menungguKurasi()->create([
            'kategori_id' => $kategori->id,
            'judul' => 'Lomba Menunggu Kurasi',
        ]);
        Lomba::factory()->draft()->create([
            'kategori_id' => $kategori->id,
            'judul' => 'Lomba Draft',
        ]);

        Sanctum::actingAs($peserta);

        $response = $this->getJson('/api/v1/lomba');

        $response->assertStatus(200)
            ->assertJsonPath('success', true)
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.judul', 'Lomba Terbit Satu')
            ->assertJsonStructure(['success', 'message', 'data', 'links', 'meta']);
    }

    public function test_pencarian_dan_filter_kategori_lomba_berfungsi(): void
    {
        $peserta = User::factory()->peserta()->create();
        $akademik = Kategori::factory()->create(['nama' => 'Akademik']);
        $olahraga = Kategori::factory()->create(['nama' => 'Olahraga']);

        Lomba::factory()->terbit()->create([
            'kategori_id' => $akademik->id,
            'judul' => 'Olimpiade Matematika Nasional',
        ]);
        Lomba::factory()->terbit()->create([
            'kategori_id' => $olahraga->id,
            'judul' => 'Turnamen Futsal Mahasiswa',
        ]);

        Sanctum::actingAs($peserta);

        $response = $this->getJson('/api/v1/lomba?q=Matematika&kategori_id=' . $akademik->id);

        $response->assertStatus(200)
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.judul', 'Olimpiade Matematika Nasional');
    }

    public function test_penyelenggara_mengubah_lomba_milik_penyelenggara_lain_mengembalikan_403(): void
    {
        $pemilik = User::factory()->penyelenggara()->create();
        $penyelenggaraLain = User::factory()->penyelenggara()->create();
        $lomba = Lomba::factory()->create(['user_id' => $pemilik->id]);

        Sanctum::actingAs($penyelenggaraLain);

        $response = $this->putJson('/api/v1/lomba/' . $lomba->id, [
            'judul' => 'Judul Diubah Pihak Lain',
        ]);

        $response->assertStatus(403)
            ->assertJsonPath('success', false)
            ->assertJsonPath('code', 'FORBIDDEN');
    }

    public function test_penyelenggara_dapat_mengubah_dan_menghapus_lomba_miliknya(): void
    {
        $pemilik = User::factory()->penyelenggara()->create();
        $lomba = Lomba::factory()->create(['user_id' => $pemilik->id]);

        Sanctum::actingAs($pemilik);

        $updateResponse = $this->putJson('/api/v1/lomba/' . $lomba->id, [
            'judul' => 'Judul Diperbarui',
        ]);

        $updateResponse->assertStatus(200)
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.judul', 'Judul Diperbarui');

        $deleteResponse = $this->deleteJson('/api/v1/lomba/' . $lomba->id);

        $deleteResponse->assertStatus(200)
            ->assertJsonPath('success', true);

        $this->assertDatabaseMissing('lomba', ['id' => $lomba->id]);
    }

    public function test_admin_dapat_mengkurasi_lomba_dan_non_admin_ditolak(): void
    {
        $admin = User::factory()->admin()->create();
        $penyelenggara = User::factory()->penyelenggara()->create();
        $lomba = Lomba::factory()->menungguKurasi()->create(['user_id' => $penyelenggara->id]);

        Sanctum::actingAs($penyelenggara);
        $this->patchJson('/api/v1/lomba/' . $lomba->id . '/kurasi', [
            'status' => Lomba::STATUS_TERBIT,
        ])->assertStatus(403)->assertJsonPath('code', 'FORBIDDEN');

        Sanctum::actingAs($admin);
        $this->patchJson('/api/v1/lomba/' . $lomba->id . '/kurasi', [
            'status' => Lomba::STATUS_TERBIT,
            'catatan' => 'Disetujui untuk tayang.',
        ])->assertStatus(200)
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.status', Lomba::STATUS_TERBIT)
            ->assertJsonPath('data.catatan_kurasi', 'Disetujui untuk tayang.');
    }

    public function test_daftar_kategori_dapat_diakses_pengguna_terautentikasi(): void
    {
        $peserta = User::factory()->peserta()->create();
        Kategori::factory()->create(['nama' => 'Akademik']);
        Kategori::factory()->create(['nama' => 'Non-Akademik']);

        Sanctum::actingAs($peserta);

        $this->getJson('/api/v1/kategori')
            ->assertStatus(200)
            ->assertJsonPath('success', true)
            ->assertJsonCount(2, 'data');
    }

    public function test_penyelenggara_mengunggah_poster_dan_menghapus_lomba(): void
    {
        Storage::fake('public');

        $penyelenggara = User::factory()->penyelenggara()->create();
        $kategori = Kategori::factory()->create();

        Sanctum::actingAs($penyelenggara);

        $png1x1 = base64_decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=');

        $response = $this->post('/api/v1/lomba', [
            'judul' => 'Lomba Dengan Poster',
            'deskripsi' => 'Deskripsi lengkap lomba.',
            'kategori_id' => $kategori->id,
            'tanggal_buka' => now()->toDateString(),
            'tanggal_tutup' => now()->addDays(5)->toDateString(),
            'gambar' => UploadedFile::fake()->createWithContent('poster.png', $png1x1),
        ], ['Accept' => 'application/json']);

        $response->assertStatus(201)
            ->assertJsonPath('success', true);

        $lomba = Lomba::firstOrFail();
        $this->assertNotNull($lomba->gambar);
        Storage::disk('public')->assertExists($lomba->gambar);
        $this->assertStringContainsString('/storage/', (string) $response->json('data.gambar'));

        $this->deleteJson('/api/v1/lomba/' . $lomba->id)->assertStatus(200);
        Storage::disk('public')->assertMissing($lomba->gambar);
    }

    public function test_update_lomba_dengan_tanggal_tutup_lebih_awal_mengembalikan_422(): void
    {
        $pemilik = User::factory()->penyelenggara()->create();
        $lomba = Lomba::factory()->create([
            'user_id' => $pemilik->id,
            'tanggal_buka' => now()->toDateString(),
            'tanggal_tutup' => now()->addDays(10)->toDateString(),
        ]);

        Sanctum::actingAs($pemilik);

        $this->putJson('/api/v1/lomba/' . $lomba->id, [
            'tanggal_tutup' => now()->subDays(2)->toDateString(),
        ])->assertStatus(422)
            ->assertJsonPath('code', 'VALIDATION_ERROR')
            ->assertJsonStructure(['errors' => ['tanggal_tutup']]);
    }
}
