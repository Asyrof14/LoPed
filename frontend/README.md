# LoPed Web Frontend

Aplikasi frontend web untuk **LoPed (Lomba Pedia)** yang dibangun menggunakan **React**, **Vite**, dan **Tailwind CSS** serta terhubung ke backend REST API Laravel (`/api/v1`).

## Fitur Utama

- **Explore** (`/`): Pencarian lomba (`q`), filter kategori (`kategori_id`), paginasi, dan kartu lomba responsif.
- **My Competition** (`/my-competitions`): Daftar lomba milik sendiri beserta filter status (`Terbit`, `Draft`, `Ditutup`).
- **Create / Edit Competition** (`/competitions/new`, `/competitions/:id/edit`): Pembuatan dan pembaruan lomba lengkap dengan unggah poster ke Cloudinary atau URL gambar.
- **Detail Lomba** (`/competitions/:id`): Informasi lomba, pendaftaran peserta (dengan catatan opsional), kurasi status (`draft`/`terbit`/`ditutup`), daftar pendaftar bagi penyelenggara, serta hapus lomba.
- **History** (`/history`): Riwayat pendaftaran lomba pengguna beserta pembatalan pendaftaran.
- **Auth** (`/login`, `/register`): Autentikasi token Bearer Laravel Sanctum.

## Menjalankan Secara Lokal

1. Pastikan backend Laravel sudah berjalan di `http://127.0.0.1:8000`:
   ```bash
   cd ../backend
   php artisan serve
   ```

2. Masuk ke direktori `frontend/`, pasang dependensi, lalu jalankan dev server:
   ```bash
   cd frontend
   npm install
   npm run dev
   ```

3. Buka `http://localhost:5173` di browser. Proxy Vite otomatis meneruskan `/api/*` dan `/storage/*` ke `http://127.0.0.1:8000` (atau salin `.env.example` ke `.env` untuk mengubah `VITE_API_BASE_URL`).

## Build Produksi

```bash
npm run build
```
