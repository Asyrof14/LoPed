<?php

namespace App\Http\Requests;

use App\Models\Lomba;
use Carbon\Carbon;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;
use Illuminate\Validation\Validator;

class UpdateLombaRequest extends FormRequest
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
            'judul' => ['sometimes', 'required', 'string', 'max:200'],
            'deskripsi' => ['sometimes', 'required', 'string'],
            'kategori_id' => ['sometimes', 'required', 'integer', 'exists:kategori,id'],
            'penyelenggara' => ['sometimes', 'nullable', 'string', 'max:150'],
            'tanggal_buka' => ['sometimes', 'required', 'date'],
            'tanggal_tutup' => ['sometimes', 'required', 'date', 'after:tanggal_buka'],
            'kuota' => ['sometimes', 'nullable', 'integer', 'min:1'],
            'gambar'   => ['sometimes', 'nullable', 'array', 'max:5'],
            'gambar.*' => ['sometimes', 'string', 'url', 'max:255'],
            'status' => ['sometimes', 'string', Rule::in(Lomba::STATUSES)],
        ];
    }

    public function withValidator(Validator $validator): void
    {
        $validator->after(function (Validator $validator) {
            if ($validator->errors()->hasAny(['tanggal_buka', 'tanggal_tutup'])) {
                return;
            }

            /** @var Lomba|null $lomba */
            $lomba = $this->route('lomba');

            $buka = $this->input('tanggal_buka', $lomba?->tanggal_buka?->toDateString());
            $tutup = $this->input('tanggal_tutup', $lomba?->tanggal_tutup?->toDateString());

            if ($buka && $tutup && Carbon::parse($tutup)->lt(Carbon::parse($buka))) {
                $validator->errors()->add('tanggal_tutup', 'Tanggal tutup tidak boleh sebelum tanggal buka.');
            }
        });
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
            'tanggal_buka.date' => 'Tanggal buka tidak valid.',
            'tanggal_tutup.date' => 'Tanggal tutup tidak valid.',
            'kuota.integer' => 'Kuota harus berupa bilangan bulat.',
            'kuota.min' => 'Kuota minimal 1.',
            'gambar.image' => 'Poster harus berupa berkas gambar.',
            'gambar.max' => 'Ukuran poster maksimal 2 MB.',
        ];
    }
}
