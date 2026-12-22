<?php

/*
|--------------------------------------------------------------------------
| التحقق من طلب استخراج العنوان من الإحداثيات
|--------------------------------------------------------------------------
*/

namespace App\Http\Requests\Api\V1\Geocoding;

use Illuminate\Foundation\Http\FormRequest;

class ReverseGeocodeRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    /**
     * @return array<string, list<string>>
     */
    public function rules(): array
    {
        return [
            'lat' => ['required', 'numeric', 'between:-90,90'],
            'lng' => ['required', 'numeric', 'between:-180,180'],
        ];
    }
}
