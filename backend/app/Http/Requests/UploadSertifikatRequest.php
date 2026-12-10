<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class UploadSertifikatRequest extends FormRequest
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
            'sertifikat' => ['required_without:sertifikat_url', 'file', 'mimes:pdf,jpg,jpeg,png,webp', 'max:5120'],
            'sertifikat_url' => ['required_without:sertifikat', 'nullable', 'url', 'max:255'],
        ];
    }

    /**
     * @return array<string, string>
     */
    public function messages(): array
    {
        return [
            'sertifikat.required_without' => 'Berkas sertifikat wajib diunggah.',
            'sertifikat.file' => 'Sertifikat harus berupa berkas yang valid.',
            'sertifikat.mimes' => 'Format sertifikat harus PDF, JPG, JPEG, PNG, atau WEBP.',
            'sertifikat.max' => 'Ukuran sertifikat maksimal 5 MB.',
            'sertifikat_url.required_without' => 'Berkas atau URL sertifikat wajib diisi.',
            'sertifikat_url.url' => 'URL sertifikat tidak valid.',
        ];
    }
}
