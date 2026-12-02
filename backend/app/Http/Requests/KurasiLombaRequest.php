<?php

namespace App\Http\Requests;

use App\Models\Lomba;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class KurasiLombaRequest extends FormRequest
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
            'status' => ['required', 'string', Rule::in([Lomba::STATUS_TERBIT, Lomba::STATUS_DITOLAK])],
            'catatan' => ['nullable', 'string', 'max:1000'],
        ];
    }

    /**
     * @return array<string, string>
     */
    public function messages(): array
    {
        return [
            'status.required' => 'Status kurasi wajib diisi.',
            'status.in' => 'Status kurasi harus bernilai terbit atau ditolak.',
            'catatan.max' => 'Catatan maksimal 1000 karakter.',
        ];
    }
}
