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
            'status' => ['required', 'string', Rule::in(Lomba::STATUSES)],
        ];
    }

    /**
     * @return array<string, string>
     */
    public function messages(): array
    {
        return [
            'status.required' => 'Status lomba wajib diisi.',
            'status.in' => 'Status lomba harus bernilai draft, terbit, atau ditutup.',
        ];
    }
}
