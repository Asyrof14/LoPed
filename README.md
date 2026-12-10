# LoPed — Sistem Kumpulan, Pencarian, dan Kurasi Lomba

Backend REST API untuk aplikasi **LoPed** yang dibangun menggunakan **Laravel** (PHP 8.4.1+), **Laravel Sanctum**, dan **PostgreSQL**. Skema database diselaraskan dengan [LoPed_skema_postgres.sql](Dokumen/LoPed_skema_postgres.sql) menggunakan satu peran akun (`role = 'user'`) dengan otorisasi berbasis kepemilikan objek (`Policy`).

## Prasyarat

- PHP >= 8.4.1 (ekstensi `pdo_pgsql`, `pgsql`, `mbstring`, `openssl`, `fileinfo`, `xml`, `ctype`, `json`)
- Composer >= 2.x
- PostgreSQL >= 15 (atau SQLite untuk pengujian lokal tanpa PostgreSQL)

## Struktur Repositori

- `backend/` — Proyek Laravel Backend v1 (REST API `/api/v1`)
- `Dokumen/` — Dokumen kebutuhan, skema SQL PostgreSQL (`LoPed_skema_postgres.sql`), dan koleksi Postman (`LoPed_Backend_v1.postman_collection.json`)
- `frontend/` — Ruang untuk aplikasi frontend web (tugas terpisah)
- `mobile/` — Ruang untuk aplikasi klien Flutter (tugas terpisah)
- `.github/workflows/ci.yml` — Alur GitHub Actions CI dengan layanan PostgreSQL

## Langkah Instalasi

1. Masuk ke direktori backend dan pasang dependensi:
   ```bash
   cd backend
   composer install
   ```

2. Salin berkas konfigurasi lingkungan dan buat `APP_KEY`:
   ```bash
   cp .env.example .env
   php artisan key:generate
   ```

3. Konfigurasi koneksi PostgreSQL pada berkas `backend/.env`:
   ```env
   DB_CONNECTION=pgsql
   DB_HOST=127.0.0.1
   DB_PORT=5432
   DB_DATABASE=loped
   DB_USERNAME=postgres
   DB_PASSWORD=postgres
   ```

4. Buat tautan penyimpanan publik untuk poster lomba:
   ```bash
   php artisan storage:link
   ```

5. Jalankan migrasi dan seeder:
   ```bash
   php artisan migrate --seed
   ```

## Menjalankan Server dan Pengujian

- Menjalankan server pengembangan lokal:
  ```bash
  cd backend
  php artisan serve
  ```
  API tersedia di `http://127.0.0.1:8000/api/v1`.

- Menjalankan seluruh pengujian otomatis (`RefreshDatabase`):
  ```bash
  cd backend
  php artisan test
  ```

## Akun Uji dari Seeder

Seluruh akun uji memiliki `role = 'user'` dan kata sandi yang sama: `password123`.

| Nama | Email | Keterangan |
| :--- | :--- | :--- |
| `User 1` | `user1@lomba.test` | Pemilik lomba 1, 2, dan 5 |
| `User 2` | `user2@lomba.test` | Pemilik lomba 3, 4, dan 6 |
| `User 3` | `user3@lomba.test` | Terdaftar di lomba 1 & 2 |
| `User 4` | `user4@lomba.test` | Terdaftar di lomba 1 |

## Daftar Endpoint (`/api/v1`)

| Metode | Path | Akses | Keterangan |
| :--- | :--- | :--- | :--- |
| `POST` | `/api/v1/auth/login` | Publik | Login dan menghasilkan token Bearer Sanctum |
| `POST` | `/api/v1/auth/register` | Publik | Registrasi akun baru (`role = 'user'`) |
| `POST` | `/api/v1/auth/logout` | Terautentikasi | Menghapus token aktif saat ini |
| `GET` | `/api/v1/kategori` | Terautentikasi | Daftar kategori lomba (`Akademik`, `Non-Akademik`) |
| `GET` | `/api/v1/lomba` | Terautentikasi | Daftar lomba berpaginasi (`q`, `kategori_id`, `page`) |
| `GET` | `/api/v1/lomba/{id}` | Terautentikasi | Detail lomba (`terbit` atau milik sendiri) |
| `POST` | `/api/v1/lomba` | Terautentikasi | Membuat lomba baru (default status `draft`, opsional unggah `gambar`) |
| `PUT` | `/api/v1/lomba/{id}` | Pemilik lomba | Memperbarui data lomba |
| `DELETE` | `/api/v1/lomba/{id}` | Pemilik lomba | Menghapus lomba |
| `PATCH` | `/api/v1/lomba/{id}/kurasi` | Pemilik lomba | Mengubah status lomba (`draft`, `terbit`, atau `ditutup`) |
| `POST` | `/api/v1/lomba/{id}/pendaftaran` | Terautentikasi | Mendaftar lomba (transaksi + `lockForUpdate`) |
| `GET` | `/api/v1/pendaftaran` | Terautentikasi | Daftar pendaftaran milik sendiri (atau pendaftar lomba milik sendiri via `?lomba_id=`) |
| `DELETE` | `/api/v1/pendaftaran/{id}` | Pemilik pendaftaran | Membatalkan pendaftaran (`status` -> `dibatalkan`) |

## Format Respons & Kode Galat Seragam

- Sukses:
  ```json
  {
    "success": true,
    "message": "Pesan keberhasilan",
    "data": {}
  }
  ```
- Galat (`401`, `403`, `404`, `422`, `409`):
  ```json
  {
    "success": false,
    "code": "VALIDATION_ERROR",
    "message": "Data yang dikirim tidak valid",
    "errors": {}
  }
  ```
  Kode galat bisnis (`409`): `LOMBA_TIDAK_TERSEDIA`, `PENDAFTARAN_DITUTUP`, `PENDAFTARAN_GANDA`, `KUOTA_PENUH`, `PENDAFTARAN_SUDAH_DIBATALKAN`.

## Pembagian Kontribusi Anggota

| No | Anggota & NIM | Fitur / Modul | Branch |
| :---: | :--- | :--- | :--- |
| 1 | **Muhammad Andra Firdaus** (`2440506053`) | Implementasi Backend Laravel (REST API `/api/v1`, Service, Policy, Error Handling, Feature Test & CI) | `feature/backend-api` |
| 2 | **Muhammad Asyrof** (`2440506047`) | Perancangan & skema database PostgreSQL (`LoPed_skema_postgres.sql`), penyelarasan tabel, constraint, dan seeder | `feature/database` |
| 3 | `<Nama Anggota 3>` (`<NIM>`) | Tim Frontend: penyelarasan kontrak API & uji endpoint via Postman, review PR | `feature/api-contract-postman` |
| 4 | `<Nama Anggota 4>` (`<NIM>`) | Tim Frontend: verifikasi skenario sukses/galat untuk UI, penyusunan laporan & README, review PR | `feature/docs-qa` |
