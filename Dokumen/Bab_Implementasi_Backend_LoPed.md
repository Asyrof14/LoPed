# Bab Implementasi Backend — LoPed (Backend v1)

> **Catatan Pengumpulan:** Sesuai format pengumpulan tugas `Pertemuan 11`, simpan/ekspor dokumen ini menjadi PDF dengan nama berkas **`SWSL11_Kel<no>_LoPed_Backend.pdf`** setelah melengkapi nomor kelompok, tabel kontribusi anggota, dan tangkapan layar bukti uji (`php artisan test` + Postman).

---

## 1. Informasi Repositori dan Rilis

- **Nama Aplikasi:** LoPed (Sistem Kumpulan, Pencarian, dan Kurasi Lomba)
- **Teknologi:** Laravel 13 (PHP 8.2+), Laravel Sanctum, PostgreSQL (dan SQLite in-memory untuk pengujian lokal)
- **Tautan Repositori GitHub:** `https://github.com/Asyrof14/LoPed`
- **Tag Rilis pada `main`:** `v0.3.0`
- **Dokumentasi & Akun Uji:** Lihat `README.md` di akar repositori (berisi prasyarat, instalasi, konfigurasi `.env` PostgreSQL, perintah `php artisan migrate --seed`, cara menjalankan server/uji, serta daftar 4 akun uji `user1@lomba.test` s.d. `user4@lomba.test` dengan kata sandi `password123`).

---

## 2. Catatan Penyelarasan Rancangan (P10 → Backend v1)

Sesuai aturan proyek (*bila implementasi menyimpang dari draf awal, catat alasannya pada dokumen*), dilakukan penyelarasan berikut bersama tim berdasarkan skema final PostgreSQL (`Dokumen/LoPed_skema_postgres.sql`):

1. **Penyatuan Peran Pengguna (`users.role = 'user'`):** Peran `admin`, `penyelenggara`, dan `peserta` disatukan menjadi satu peran tunggal `'user'`. Setiap pengguna dapat memposting lomba sekaligus mendaftar ke lomba lain. Pembatasan hak akses ubah, hapus, ubah status lomba, dan pembatalan pendaftaran diterapkan melalui **otorisasi tingkat objek (`Policy`)** berdasarkan kepemilikan (`user_id === $user->id`).
2. **Penyelarasan Status & Kolom Tabel `lomba`:** Nilai `status` diselaraskan menjadi `draft`, `terbit`, dan `ditutup` (default `draft`) serta kolom `catatan_kurasi` ditiadakan agar cocok dengan constraint `CHECK (status IN ('draft', 'terbit', 'ditutup'))` pada PostgreSQL.
3. **Penambahan Rate Limiting & Galat `429`:** Endpoint publik autentikasi dibatasi `throttle:10,1` dan endpoint terproteksi `throttle:60,1` dengan respons seragam `429 TOO_MANY_REQUESTS`.

---

## 3. Pemetaan Rancangan → Berkas Implementasi

| Elemen Rancangan | Diwujudkan Menjadi (Laravel) | Berkas di Repositori (`backend/`) |
| :--- | :--- | :--- |
| **ERD (entitas, PK/FK, indeks, constraint)** | Migration Laravel | `database/migrations/0001_01_01_000000_create_users_table.php`<br>`database/migrations/2026_12_02_071906_create_personal_access_tokens_table.php`<br>`database/migrations/2026_12_02_080001_create_kategori_table.php`<br>`database/migrations/2026_12_02_080002_create_lomba_table.php`<br>`database/migrations/2026_12_02_080003_create_pendaftaran_table.php` |
| **Model, relasi, & scope pencarian** | Eloquent Model + Scope | `app/Models/User.php`, `app/Models/Kategori.php`, `app/Models/Lomba.php`, `app/Models/Pendaftaran.php` |
| **Data uji & factory** | Factory & Seeder | `database/factories/{User,Kategori,Lomba,Pendaftaran}Factory.php`<br>`database/seeders/{Database,User,Kategori,Lomba,Pendaftaran}Seeder.php` |
| **Spesifikasi endpoint (`/api/v1`)** | Route + Controller tipis | `routes/api.php`<br>`app/Http/Controllers/Api/V1/{Auth,Kategori,Lomba,Pendaftaran}Controller.php` |
| **Kontrak request (validasi)** | Form Request | `app/Http/Requests/{Login,Register,StoreLomba,UpdateLomba,KurasiLomba,StorePendaftaran}Request.php` |
| **Kontrak respons JSON** | API Resource & Collection | `app/Http/Resources/{User,Kategori,Lomba,Pendaftaran}Resource.php`, `app/Http/Resources/LombaCollection.php`, `app/Support/ApiResponse.php` |
| **Aturan bisnis utama** | Service Class + Transaksi | `app/Services/PendaftaranService.php` |
| **Otorisasi & kepemilikan objek** | Middleware `auth:sanctum` + Policy | `app/Policies/LombaPolicy.php`, `app/Policies/PendaftaranPolicy.php`, `app/Providers/AppServiceProvider.php` |
| **Kode galat seragam (401–429)** | Custom Exception + Handler | `app/Exceptions/BusinessException.php`, `bootstrap/app.php` |
| **Pengujian otomatis & CI** | Feature Test & GitHub Actions | `tests/Feature/{Auth,Lomba,Pendaftaran}Test.php`, `.github/workflows/ci.yml` |

---

## 4. Potongan Kode Inti

### 4.1 Routing API (`/api/v1`) — `backend/routes/api.php`

```php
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
        Route::get('/pendaftaran', [PendaftaranController::class, 'index']);
        Route::delete('/pendaftaran/{pendaftaran}', [PendaftaranController::class, 'destroy']);
    });
});
```

### 4.2 Service Class (Transaksi & Penguncian Kuota) — `backend/app/Services/PendaftaranService.php`

```php
public function daftar(User $user, Lomba $lomba, ?string $catatan = null): Pendaftaran
{
    return DB::transaction(function () use ($user, $lomba, $catatan): Pendaftaran {
        $lockedLomba = Lomba::whereKey($lomba->id)->lockForUpdate()->firstOrFail();

        if ($lockedLomba->status === Lomba::STATUS_DITUTUP) {
            throw new BusinessException('PENDAFTARAN_DITUTUP', 'Pendaftaran lomba sudah ditutup.');
        }
        if ($lockedLomba->status !== Lomba::STATUS_TERBIT) {
            throw new BusinessException('LOMBA_TIDAK_TERSEDIA', 'Lomba belum terbit atau tidak tersedia untuk pendaftaran.');
        }

        $today = now()->startOfDay();
        if ($today->lt($lockedLomba->tanggal_buka->copy()->startOfDay()) || $today->gt($lockedLomba->tanggal_tutup->copy()->startOfDay())) {
            throw new BusinessException('PENDAFTARAN_DITUTUP', 'Pendaftaran lomba sudah ditutup atau belum dibuka.');
        }

        $existing = Pendaftaran::where('user_id', $user->id)->where('lomba_id', $lockedLomba->id)->first();
        if ($existing && $existing->status === Pendaftaran::STATUS_TERDAFTAR) {
            throw new BusinessException('PENDAFTARAN_GANDA', 'Anda sudah terdaftar pada lomba ini.');
        }

        if ($lockedLomba->kuota !== null) {
            $jumlahAktif = Pendaftaran::where('lomba_id', $lockedLomba->id)
                ->where('status', Pendaftaran::STATUS_TERDAFTAR)
                ->count();
            if ($jumlahAktif >= $lockedLomba->kuota) {
                throw new BusinessException('KUOTA_PENUH', 'Kuota pendaftaran lomba sudah penuh.');
            }
        }
        // Simpan baru atau aktifkan kembali pendaftaran yang sebelumnya dibatalkan
        // ...
    });
}
```

### 4.3 Otorisasi Tingkat Objek (Policy) — `backend/app/Policies/LombaPolicy.php`

```php
class LombaPolicy
{
    public function view(User $user, Lomba $lomba): bool
    {
        return $lomba->status === Lomba::STATUS_TERBIT || $lomba->user_id === $user->id;
    }

    public function update(User $user, Lomba $lomba): bool
    {
        return $lomba->user_id === $user->id;
    }

    public function delete(User $user, Lomba $lomba): bool
    {
        return $lomba->user_id === $user->id;
    }

    public function kurasi(User $user, Lomba $lomba): bool
    {
        return $lomba->user_id === $user->id;
    }
}
```

### 4.4 Penanganan Galat Terpusat — `backend/bootstrap/app.php`

Seluruh exception pada rute `/api/*` dipetakan ke format seragam `{"success": false, "code": "...", "message": "...", "errors"?: ...}` untuk `BusinessException` (`409`), `ValidationException` (`422`), `AuthenticationException` (`401`), `AuthorizationException`/`AccessDeniedHttpException` (`403`), `ModelNotFoundException`/`NotFoundHttpException` (`404`), dan `TooManyRequestsHttpException` (`429`).

---

## 5. Tabel Endpoint Aktual (`/api/v1`)

| No | Metode | Path | Akses / Otorisasi | Status Sukses | Keterangan |
| :---: | :--- | :--- | :--- | :---: | :--- |
| 1 | `POST` | `/api/v1/auth/login` | Publik (`throttle:10,1`) | `200` | Validasi kredensial dan mengembalikan token Sanctum + `UserResource` |
| 2 | `POST` | `/api/v1/auth/register` | Publik (`throttle:10,1`) | `201` | Membuat akun baru (`role = 'user'`) + token Sanctum |
| 3 | `POST` | `/api/v1/auth/logout` | Terautentikasi | `200` | Mencabut token Bearer yang sedang dipakai |
| 4 | `GET` | `/api/v1/kategori` | Terautentikasi | `200` | Mengambil daftar kategori lomba |
| 5 | `GET` | `/api/v1/lomba` | Terautentikasi | `200` | Daftar lomba berpaginasi (`q`, `kategori_id`, `status`, `page`) |
| 6 | `GET` | `/api/v1/lomba/{lomba}` | Terautentikasi + `LombaPolicy::view` | `200` | Detail lomba (`terbit` atau milik sendiri) |
| 7 | `POST` | `/api/v1/lomba` | Terautentikasi | `201` | Membuat lomba baru (default `draft`, dukung unggah `gambar`) |
| 8 | `PUT` | `/api/v1/lomba/{lomba}` | Pemilik (`LombaPolicy::update`) | `200` | Memperbarui data lomba milik sendiri |
| 9 | `DELETE` | `/api/v1/lomba/{lomba}` | Pemilik (`LombaPolicy::delete`) | `200` | Menghapus lomba dan file poster lokal |
| 10 | `PATCH` | `/api/v1/lomba/{lomba}/kurasi` | Pemilik (`LombaPolicy::kurasi`) | `200` | Mengubah status lomba (`draft`, `terbit`, `ditutup`) |
| 11 | `POST` | `/api/v1/lomba/{lomba}/pendaftaran` | Terautentikasi | `201` | Mendaftar lomba melalui `PendaftaranService::daftar` |
| 12 | `GET` | `/api/v1/pendaftaran` | Terautentikasi | `200` | Daftar pendaftaran milik sendiri (atau pendaftar lomba sendiri via `?lomba_id=`) |
| 13 | `DELETE` | `/api/v1/pendaftaran/{pendaftaran}` | Pemilik (`PendaftaranPolicy::delete`) | `200` | Membatalkan pendaftaran (`status` → `dibatalkan`) |

---

## 6. Tabel Galat (Peta Galat API)

Seluruh galat mengembalikan struktur JSON seragam:
```json
{
  "success": false,
  "code": "NAMA_KODE_GALAT",
  "message": "Pesan galat berbahasa Indonesia",
  "errors": { "kolom": ["Detail validasi (khusus 422)"] }
}
```

| HTTP | `code` | Sumber / Pemicu | Penanganan di Klien (Flutter / Postman) |
| :---: | :--- | :--- | :--- |
| `401` | `UNAUTHENTICATED` | Token tidak dikirim, salah, dicabut (`logout`), atau login gagal | Arahkan pengguna ke layar login |
| `403` | `FORBIDDEN` | Otorisasi Policy gagal (mengakses/mengubah objek milik pengguna lain) | Tampilkan pesan tidak berhak melakukan aksi |
| `404` | `NOT_FOUND` | ID `lomba` / `pendaftaran` atau rute tidak ditemukan | Tampilkan pesan data tidak ditemukan |
| `409` | `LOMBA_TIDAK_TERSEDIA` | Mendaftar ke lomba berstatus `draft` | Tampilkan pesan lomba belum tersedia |
| `409` | `PENDAFTARAN_DITUTUP` | Status lomba `ditutup` atau tanggal hari ini di luar rentang buka–tutup | Tampilkan pesan pendaftaran sudah tutup |
| `409` | `PENDAFTARAN_GANDA` | Pengguna sudah berstatus `terdaftar` pada lomba yang sama | Tampilkan pesan sudah terdaftar |
| `409` | `KUOTA_PENUH` | Jumlah pendaftar `terdaftar` sudah mencapai `kuota` | Tampilkan pesan kuota lomba penuh |
| `409` | `PENDAFTARAN_SUDAH_DIBATALKAN` | Membatalkan pendaftaran yang statusnya sudah `dibatalkan` | Perbarui tampilan status pendaftaran |
| `422` | `VALIDATION_ERROR` | Validasi `FormRequest` gagal (mis. judul kosong, tanggal tutup < buka) | Tampilkan pesan galat per kolom (`errors`) |
| `429` | `TOO_MANY_REQUESTS` | Melebihi batas `throttle` (`10/menit` auth, `60/menit` API) | Tampilkan pesan tunggu beberapa saat |

---

## 7. Bukti Uji (`php artisan test` & Koleksi Postman)

### 7.1 Hasil Pengujian Otomatis (`php artisan test`)

- **Perintah:** `php artisan test` (dengan `RefreshDatabase` dan `Factory`)
- **Total Hasil:** **31 tests passed (152 assertions)** — mencakup `Unit/ExampleTest`, `Feature/ExampleTest`, `Feature/AuthTest` (5 test), `Feature/LombaTest` (14 test), dan `Feature/PendaftaranTest` (10 test).

> **[TEMPELKAN TANGKAPAN LAYAR OUTPUT `php artisan test` DI SINI]**

### 7.2 Uji Manual via Koleksi Postman (`Dokumen/LoPed_Backend_v1.postman_collection.json`)

> **[TEMPELKAN TANGKAPAN LAYAR KOLEKSI POSTMAN — REQUEST SUKSES (`200`/`201`) DI SINI]**
> *(Disarankan: `Login`, `Buat Lomba (201)`, `Daftar ke Lomba (201)`)*

> **[TEMPELKAN TANGKAPAN LAYAR KOLEKSI POSTMAN — REQUEST GALAT (`401`/`403`/`404`/`422`/`409`) DI SINI]**
> *(Disarankan: `422 Validasi Input`, `403 Ubah Lomba Milik Orang Lain`, `409 Kuota Penuh` atau `409 Pendaftaran Ditutup`)*

---

## 8. Tabel Kontribusi Anggota

*(Lengkapi tabel berikut dengan nama, NIM, dan tautan Pull Request masing-masing anggota sebelum diekspor ke PDF.)*

| No | Nama Anggota & NIM | Peran / Modul | Branch Git | Pull Request & Reviewer |
| :---: | :--- | :--- | :--- | :--- |
| 1 | **Muhammad Andra Firdaus** (`2440506053`) | Backend: REST API `/api/v1`, `PendaftaranService`, Policy, Error Handling, Feature Test & CI | `feature/backend-api` | `PR #... (reviewed by ...)` |
| 2 | **Muhammad Asyrof** (`2440506047`) | Database: Skema PostgreSQL (`LoPed_skema_postgres.sql`), constraint, indeks, dan penyelarasan seeder | `feature/database` | `PR #... (reviewed by ...)` |
| 3 | `<Nama Anggota 3> (<NIM>)` | Tim Frontend: Penyelarasan kontrak API & uji endpoint via koleksi Postman | `feature/api-contract-postman` | `PR #... (reviewed by ...)` |
| 4 | `<Nama Anggota 4> (<NIM>)` | Tim Frontend: Verifikasi skenario sukses/galat untuk integrasi UI, dokumentasi laporan & README | `feature/docs-qa` | `PR #... (reviewed by ...)` |
