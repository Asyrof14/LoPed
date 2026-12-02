<?php

namespace App\Http\Requests;

use App\Models\Lomba;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class StoreLombaRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        return [
            'judul' => ['required', 'string', 'max:200'],
            'deskripsi' => ['required', 'string'],
            'kategori_id' => ['required', 'integer', 'exists:kategori,id'],
            'penyelenggara' => ['nullable', 'string', 'max:150'],
            'tanggal_buka' => ['required', 'date'],
            'tanggal_tutup' => ['required', 'date', 'after_or_equal:tanggal_buka'],
            'kuota' => ['nullable', 'integer', 'min:1'],
            'gambar' => ['nullable', 'image', 'max:2048'],
            'status' => ['nullable', 'string', Rule::in([Lomba::STATUS_DRAFT, Lomba::STATUS_MENUNGGU_KURASI, Lomba::STATUS_TERBIT])],
        ];
    }

    /**
     * @return array<string, string>
     */
    public function messages(): array
    {
        return [
            'judul.required' => 'Judul wajib diisi.',
            'judul.max' => 'Judul maksimal 200 karakter.',
            'deskripsi.required' => 'Deskripsi wajib diisi.',
            'kategori_id.required' => 'Kategori wajib dipilih.',
            'kategori_id.exists' => 'Kategori tidak ditemukan.',
            'tanggal_buka.required' => 'Tanggal buka wajib diisi.',
            'tanggal_buka.date' => 'Tanggal buka tidak valid.',
            'tanggal_tutup.required' => 'Tanggal tutup wajib diisi.',
            'tanggal_tutup.date' => 'Tanggal tutup tidak valid.',
            'tanggal_tutup.after_or_equal' => 'Tanggal tutup tidak boleh sebelum tanggal buka.',
            'kuota.integer' => 'Kuota harus berupa bilangan bulat.',
            'kuota.min' => 'Kuota minimal 1.',
            'gambar.image' => 'Poster harus berupa berkas gambar.',
            'gambar.max' => 'Ukuran poster maksimal 2 MB.',
        ];
    }
}
