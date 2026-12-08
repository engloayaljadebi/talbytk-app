<?php

declare(strict_types=1);

namespace App\Http\Requests\Api\V1\Business;

use App\Models\User;
use App\Rules\MaxBytes;
use App\Support\ContactValueNormalizer;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;
use Illuminate\Validation\Rules\Password;
use Illuminate\Validation\Validator;

final class StoreBusinessEmployeeRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    protected function prepareForValidation(): void
    {
        $this->merge([
            'username' => ContactValueNormalizer::username(
                $this->input('username'),
            ),
            'display_name' => trim((string) $this->input('display_name')),
            'role_code' => strtolower(trim((string) $this->input('role_code', 'staff'))),
        ]);
    }

    /**
     * @return array<string, mixed>
     */
    public function rules(): array
    {
        return [
            'display_name' => ['required', 'string', 'min:2', 'max:160'],
            'username' => [
                'required',
                'string',
                'min:3',
                'max:50',
                ContactValueNormalizer::USERNAME_VALIDATION_RULE,
            ],
            'password' => [
                'bail',
                'required',
                'string',
                Password::min(8),
                'max:72',
                new MaxBytes(72),
            ],
            'role_code' => ['required', 'string', Rule::in(['staff', 'manager'])],
        ];
    }

    /**
     * @return list<\Closure(Validator): void>
     */
    public function after(): array
    {
        return [
            function (Validator $validator): void {
                if ($validator->errors()->isNotEmpty()) {
                    return;
                }

                $usernameExists = User::withTrashed()
                    ->whereRaw(
                        'LOWER(username) = ?',
                        [$this->string('username')->lower()->toString()],
                    )
                    ->exists();

                if ($usernameExists) {
                    $validator->errors()->add(
                        'username',
                        'اسم المستخدم مستخدم مسبقًا.',
                    );
                }
            },
        ];
    }
}
