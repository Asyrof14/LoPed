# LoPed — Sistem Kumpulan, Pencarian, dan Kurasi Lomba

Backend REST API untuk aplikasi **LoPed** yang dibangun menggunakan **Laravel** (PHP 8.2+), **Laravel Sanctum**, dan **PostgreSQL**. Seluruh pengguna menggunakan satu akun terpadu yang dapat membuat/mengelola lomba miliknya sendiri sekaligus mencari dan mendaftar ke lomba yang terbit, dengan otorisasi berbasis kepemilikan objek (`Policy`).

## Prasyarat

- PHP >= 8.2 (ekstensi `pdo_pgsql`, `pgsql`, `mbstring`, `openssl`, `fileinfo`, `xml`, `ctype`, `json`)
- Composer >= 2.x
- PostgreSQL >= 15 (atau SQLite untuk pengujian lokal tanpa PostgreSQL)

## Struktur Repositori

- `backend/` — Proyek Laravel Backend v1 (REST API `/api/v1`)
- `Dokumen/` — Dokumen spesifikasi kebutuhan dan koleksi Postman (`LoPed_Backend_v1.postman_collection.json`)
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

Seluruh akun uji menggunakan kata sandi yang sama: `password123`.

| Nama | Email | Keterangan |
| :--- | :--- | :--- |
| `Pengguna Satu` | `user1@lomba.test` | Akun uji utama (memiliki beberapa lomba & pendaftaran contoh) |
| `Pengguna Dua` | `user2@lomba.test` | Akun uji kedua |
| `Pengguna Tiga` | `user3@lomba.test` | Akun uji ketiga |

## Daftar Endpoint (`/api/v1`)

| Metode | Path | Akses | Keterangan |
| :--- | :--- | :--- | :--- |
| `POST` | `/api/v1/auth/login` | Publik | Login dan menghasilkan token Bearer Sanctum |
| `POST` | `/api/v1/auth/register` | Publik | Registrasi akun baru |
| `POST` | `/api/v1/auth/logout` | Terautentikasi | Menghapus token aktif saat ini |
| `GET` | `/api/v1/kategori` | Terautentikasi | Daftar kategori lomba |
| `GET` | `/api/v1/lomba` | Terautentikasi | Daftar lomba berpaginasi (`q`, `kategori_id`, `page`) |
| `GET` | `/api/v1/lomba/{id}` | Terautentikasi | Detail lomba (`terbit` atau milik sendiri) |
| `POST` | `/api/v1/lomba` | Terautentikasi | Membuat lomba baru (opsional unggah poster `gambar`) |
| `PUT` | `/api/v1/lomba/{id}` | Pemilik lomba | Memperbarui data lomba |
| `DELETE` | `/api/v1/lomba/{id}` | Pemilik lomba | Menghapus lomba |
| `PATCH` | `/api/v1/lomba/{id}/kurasi` | Pemilik lomba | Mengubah status kurasi lomba (`terbit` atau `ditolak`) |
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

| Anggota | Fitur / Modul | Branch |
| :--- | :--- | :--- |
| Anggota 1 | Skema database, migrasi, model, factory, dan seeder | `feature/database` |
| Anggota 2 | Autentikasi Sanctum & otorisasi kepemilikan objek (Policy) | `feature/auth-rbac` |
| Anggota 3 | CRUD & kurasi lomba, Form Request, API Resource | `feature/lomba-crud` |
| Anggota 4 | Pendaftaran lomba (`PendaftaranService`), error handler, test & CI | `feature/pendaftaran-ci` |
