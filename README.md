# LoPed — Sistem Kumpulan, Pencarian, dan Kurasi Lomba

Backend REST API untuk aplikasi **LoPed** yang dibangun menggunakan **Laravel** (PHP 8.2+), **Laravel Sanctum**, dan **PostgreSQL**. Sistem ini mendukung pengelolaan lomba oleh penyelenggara, kurasi lomba oleh admin, serta pencarian dan pendaftaran lomba oleh peserta.

## Prasyarat

- PHP >= 8.2 (ekstensi `pdo_pgsql`, `pgsql`, `mbstring`, `openssl`, `fileinfo`, `xml`, `ctype`, `json`)
- Composer >= 2.x
- PostgreSQL >= 15 (atau SQLite untuk pengujian lokal tanpa PostgreSQL)

## Struktur Repositori

- `backend/` — Proyek Laravel Backend v1 (REST API `/api/v1`)
- `Dokumen/` — Dokumen spesifikasi kebutuhan backend & database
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

| Peran | Email | Keterangan |
| :--- | :--- | :--- |
| `admin` | `admin@lomba.test` | Mengkurasi lomba dan mengelola seluruh data |
| `penyelenggara` | `penyelenggara1@lomba.test` | Membuat dan mengelola lomba miliknya |
| `penyelenggara` | `penyelenggara2@lomba.test` | Membuat dan mengelola lomba miliknya |
| `peserta` | `peserta1@lomba.test` | Melihat lomba terbit, mendaftar, dan membatalkan |
| `peserta` | `peserta2@lomba.test` | Akun peserta uji kedua |
| `peserta` | `peserta3@lomba.test` | Akun peserta uji ketiga |

## Daftar Endpoint (`/api/v1`)

| Metode | Path | Akses | Keterangan |
| :--- | :--- | :--- | :--- |
| `POST` | `/api/v1/auth/login` | Publik | Login dan menghasilkan token Bearer Sanctum |
| `POST` | `/api/v1/auth/register` | Publik | Registrasi akun baru dengan peran `peserta` |
| `POST` | `/api/v1/auth/logout` | Terautentikasi | Menghapus token aktif saat ini |
| `GET` | `/api/v1/kategori` | Terautentikasi | Daftar kategori lomba |
| `GET` | `/api/v1/lomba` | Terautentikasi | Daftar lomba berpaginasi (`q`, `kategori_id`, `page`) |
| `GET` | `/api/v1/lomba/{id}` | Terautentikasi | Detail lomba (mengikuti aturan visibilitas peran) |
| `POST` | `/api/v1/lomba` | `penyelenggara`, `admin` | Membuat lomba baru (opsional unggah poster `gambar`) |
| `PUT` | `/api/v1/lomba/{id}` | Pemilik, `admin` | Memperbarui data lomba |
| `DELETE` | `/api/v1/lomba/{id}` | Pemilik, `admin` | Menghapus lomba |
| `PATCH` | `/api/v1/lomba/{id}/kurasi` | `admin` | Mengkurasi lomba (`terbit` atau `ditolak`) |
| `POST` | `/api/v1/lomba/{id}/pendaftaran` | `peserta` | Mendaftar lomba (transaksi + `lockForUpdate`) |
| `GET` | `/api/v1/pendaftaran` | Terautentikasi | Daftar pendaftaran sesuai peran (`peserta`/`penyelenggara`/`admin`) |
| `DELETE` | `/api/v1/pendaftaran/{id}` | Pemilik, `admin` | Membatalkan pendaftaran (`status` -> `dibatalkan`) |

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
| Anggota 2 | Autentikasi Sanctum & otorisasi RBAC (Policy) | `feature/auth-rbac` |
| Anggota 3 | CRUD & kurasi lomba, Form Request, API Resource | `feature/lomba-crud` |
| Anggota 4 | Pendaftaran lomba (`PendaftaranService`), error handler, test & CI | `feature/pendaftaran-ci` |
