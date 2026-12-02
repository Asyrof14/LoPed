<?php

namespace Tests\Feature;

use App\Models\Lomba;
use App\Models\Pendaftaran;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class PendaftaranTest extends TestCase
{
    use RefreshDatabase;

    public function test_peserta_dapat_mendaftar_ke_lomba_terbit(): void
    {
        $peserta = User::factory()->peserta()->create();
        $lomba = Lomba::factory()->terbit()->create(['kuota' => 10]);

        Sanctum::actingAs($peserta);

        $response = $this->postJson('/api/v1/lomba/' . $lomba->id . '/pendaftaran', [
            'catatan' => 'Siap berpartisipasi.',
        ]);

        $response->assertStatus(201)
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.status', Pendaftaran::STATUS_TERDAFTAR)
            ->assertJsonPath('data.catatan', 'Siap berpartisipasi.')
            ->assertJsonPath('data.lomba.sisa_kuota', 9);

        $this->assertDatabaseHas('pendaftaran', [
            'user_id' => $peserta->id,
            'lomba_id' => $lomba->id,
            'status' => Pendaftaran::STATUS_TERDAFTAR,
        ]);
    }

    public function test_peserta_mendaftar_dua_kali_ke_lomba_sama_mengembalikan_409(): void
    {
        $peserta = User::factory()->peserta()->create();
        $lomba = Lomba::factory()->terbit()->create(['kuota' => 10]);

        Pendaftaran::factory()->create([
            'user_id' => $peserta->id,
            'lomba_id' => $lomba->id,
            'status' => Pendaftaran::STATUS_TERDAFTAR,
        ]);

        Sanctum::actingAs($peserta);

        $response = $this->postJson('/api/v1/lomba/' . $lomba->id . '/pendaftaran');

        $response->assertStatus(409)
            ->assertJsonPath('success', false)
            ->assertJsonPath('code', 'PENDAFTARAN_GANDA');
    }

    public function test_peserta_mendaftar_ke_lomba_yang_sudah_tutup_mengembalikan_409(): void
    {
        $peserta = User::factory()->peserta()->create();
        $lomba = Lomba::factory()->terbit()->ditutup()->create();

        Sanctum::actingAs($peserta);

        $response = $this->postJson('/api/v1/lomba/' . $lomba->id . '/pendaftaran');

        $response->assertStatus(409)
            ->assertJsonPath('success', false)
            ->assertJsonPath('code', 'PENDAFTARAN_DITUTUP');
    }

    public function test_peserta_mendaftar_ke_lomba_dengan_kuota_penuh_mengembalikan_409(): void
    {
        $peserta1 = User::factory()->peserta()->create();
        $peserta2 = User::factory()->peserta()->create();
        $lomba = Lomba::factory()->terbit()->create(['kuota' => 1]);

        Pendaftaran::factory()->create([
            'user_id' => $peserta1->id,
            'lomba_id' => $lomba->id,
            'status' => Pendaftaran::STATUS_TERDAFTAR,
        ]);

        Sanctum::actingAs($peserta2);

        $response = $this->postJson('/api/v1/lomba/' . $lomba->id . '/pendaftaran');

        $response->assertStatus(409)
            ->assertJsonPath('success', false)
            ->assertJsonPath('code', 'KUOTA_PENUH');
    }

    public function test_peserta_mendaftar_ke_lomba_belum_terbit_mengembalikan_409(): void
    {
        $peserta = User::factory()->peserta()->create();
        $lomba = Lomba::factory()->menungguKurasi()->create();

        Sanctum::actingAs($peserta);

        $response = $this->postJson('/api/v1/lomba/' . $lomba->id . '/pendaftaran');

        $response->assertStatus(409)
            ->assertJsonPath('success', false)
            ->assertJsonPath('code', 'LOMBA_TIDAK_TERSEDIA');
    }

    public function test_penyelenggara_dan_admin_tidak_dapat_mendaftar_ke_lomba(): void
    {
        $lomba = Lomba::factory()->terbit()->create();

        $penyelenggara = User::factory()->penyelenggara()->create();
        Sanctum::actingAs($penyelenggara);
        $this->postJson('/api/v1/lomba/' . $lomba->id . '/pendaftaran')
            ->assertStatus(403)
            ->assertJsonPath('code', 'FORBIDDEN');

        $admin = User::factory()->admin()->create();
        Sanctum::actingAs($admin);
        $this->postJson('/api/v1/lomba/' . $lomba->id . '/pendaftaran')
            ->assertStatus(403)
            ->assertJsonPath('code', 'FORBIDDEN');
    }

    public function test_peserta_melihat_dan_membatalkan_pendaftaran_milik_sendiri(): void
    {
        $peserta = User::factory()->peserta()->create();
        $pendaftaran = Pendaftaran::factory()->create([
            'user_id' => $peserta->id,
            'status' => Pendaftaran::STATUS_TERDAFTAR,
        ]);

        Sanctum::actingAs($peserta);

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

    public function test_peserta_tidak_dapat_membatalkan_pendaftaran_milik_peserta_lain(): void
    {
        $pemilik = User::factory()->peserta()->create();
        $pesertaLain = User::factory()->peserta()->create();
        $pendaftaran = Pendaftaran::factory()->create([
            'user_id' => $pemilik->id,
            'status' => Pendaftaran::STATUS_TERDAFTAR,
        ]);

        Sanctum::actingAs($pesertaLain);

        $this->deleteJson('/api/v1/pendaftaran/' . $pendaftaran->id)
            ->assertStatus(403)
            ->assertJsonPath('code', 'FORBIDDEN');
    }

    public function test_peserta_dapat_mendaftar_ulang_setelah_membatalkan(): void
    {
        $peserta = User::factory()->peserta()->create();
        $lomba = Lomba::factory()->terbit()->create(['kuota' => 5]);

        Pendaftaran::factory()->dibatalkan()->create([
            'user_id' => $peserta->id,
            'lomba_id' => $lomba->id,
        ]);

        Sanctum::actingAs($peserta);

        $this->postJson('/api/v1/lomba/' . $lomba->id . '/pendaftaran', [
            'catatan' => 'Daftar ulang.',
        ])->assertStatus(201)
            ->assertJsonPath('data.status', Pendaftaran::STATUS_TERDAFTAR)
            ->assertJsonPath('data.catatan', 'Daftar ulang.');
    }

    public function test_penyelenggara_hanya_melihat_pendaftar_lomba_miliknya_dan_tidak_bisa_membatalkan(): void
    {
        $penyelenggaraA = User::factory()->penyelenggara()->create();
        $penyelenggaraB = User::factory()->penyelenggara()->create();

        $lombaA = Lomba::factory()->terbit()->create(['user_id' => $penyelenggaraA->id]);
        $lombaB = Lomba::factory()->terbit()->create(['user_id' => $penyelenggaraB->id]);

        $pendaftaranA = Pendaftaran::factory()->create(['lomba_id' => $lombaA->id]);
        Pendaftaran::factory()->create(['lomba_id' => $lombaB->id]);

        Sanctum::actingAs($penyelenggaraA);

        $this->getJson('/api/v1/pendaftaran')
            ->assertStatus(200)
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.id', $pendaftaranA->id);

        $this->deleteJson('/api/v1/pendaftaran/' . $pendaftaranA->id)
            ->assertStatus(403)
            ->assertJsonPath('code', 'FORBIDDEN');
    }
}
