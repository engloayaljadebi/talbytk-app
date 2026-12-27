<?php

/*
|--------------------------------------------------------------------------
| توحيد أسماء محافظات اليمن - GovernorateNormalizer
|--------------------------------------------------------------------------
|
| المسؤوليات:
| - إزالة كلمة "محافظة" قبل المطابقة.
| - مطابقة الاسم مع القائمة المعتمدة (22 محافظة).
| - إرجاع null عند عدم التأكد من المطابقة بدون تخمين.
|
*/

namespace App\Support;

class GovernorateNormalizer
{
    public const INVALID_MESSAGE = 'اسم المحافظة غير معروف. يرجى اختيار محافظة يمنية معتمدة.';

    /**
     * @var list<string>
     */
    public const CANONICAL = [
        'أمانة العاصمة',
        'صنعاء',
        'عدن',
        'تعز',
        'الحديدة',
        'إب',
        'ذمار',
        'حضرموت',
        'حجة',
        'صعدة',
        'عمران',
        'المحويت',
        'ريمة',
        'البيضاء',
        'مأرب',
        'الجوف',
        'شبوة',
        'أبين',
        'لحج',
        'الضالع',
        'المهرة',
        'سقطرى',
    ];

    /**
     * @var array<string, string>
     */
    private const ALIASES = [
        'امانه العاصمه' => 'أمانة العاصمة',
        'امانه العاصمه صنعاء' => 'أمانة العاصمة',
        'amanat al asimah' => 'أمانة العاصمة',
        'amanat alasimah' => 'أمانة العاصمة',
        'sanaa secretariat' => 'أمانة العاصمة',

        'صنعاء' => 'صنعاء',
        'sanaa' => 'صنعاء',
        "sana'a" => 'صنعاء',
        'sana‘a' => 'صنعاء',
        'sana’a' => 'صنعاء',

        'عدن' => 'عدن',
        'aden' => 'عدن',

        'تعز' => 'تعز',
        'taiz' => 'تعز',
        'taizz' => 'تعز',

        'الحديده' => 'الحديدة',
        'al hudaydah' => 'الحديدة',
        'hodeidah' => 'الحديدة',
        'hudaydah' => 'الحديدة',

        'اب' => 'إب',
        'ibb' => 'إب',

        'ذمار' => 'ذمار',
        'dhamar' => 'ذمار',

        'حضرموت' => 'حضرموت',
        'hadhramaut' => 'حضرموت',
        'hadramaut' => 'حضرموت',
        'hadramout' => 'حضرموت',

        'حجه' => 'حجة',
        'hajjah' => 'حجة',

        'صعده' => 'صعدة',
        'saada' => 'صعدة',
        'sadah' => 'صعدة',
        "sa'dah" => 'صعدة',
        'sa‘dah' => 'صعدة',
        'sa’dah' => 'صعدة',

        'عمران' => 'عمران',
        'amran' => 'عمران',

        'المحويت' => 'المحويت',
        'al mahwit' => 'المحويت',
        'mahwit' => 'المحويت',

        'ريمه' => 'ريمة',
        'raymah' => 'ريمة',
        'raimah' => 'ريمة',

        'البيضاء' => 'البيضاء',
        'al bayda' => 'البيضاء',
        'bayda' => 'البيضاء',

        'مارب' => 'مأرب',
        'marib' => 'مأرب',
        "ma'rib" => 'مأرب',

        'الجوف' => 'الجوف',
        'al jawf' => 'الجوف',
        'jawf' => 'الجوف',

        'شبوه' => 'شبوة',
        'shabwah' => 'شبوة',
        'shabwa' => 'شبوة',

        'ابين' => 'أبين',
        'abyan' => 'أبين',

        'لحج' => 'لحج',
        'lahij' => 'لحج',
        'lahj' => 'لحج',

        'الضالع' => 'الضالع',
        'ad dali' => 'الضالع',
        "ad dali'" => 'الضالع',
        'al dhale' => 'الضالع',
        'dhale' => 'الضالع',
        'dali' => 'الضالع',

        'المهره' => 'المهرة',
        'al mahrah' => 'المهرة',
        'mahrah' => 'المهرة',
        'mahra' => 'المهرة',

        'سقطري' => 'سقطرى',
        'ارخبيل سقطري' => 'سقطرى',
        'socotra' => 'سقطرى',
    ];

    public static function normalize(?string $value): ?string
    {
        if ($value === null) {
            return null;
        }

        $cleaned = self::clean($value);

        if ($cleaned === '') {
            return null;
        }

        if (in_array(trim($value), self::CANONICAL, true)) {
            return trim($value);
        }

        return self::ALIASES[$cleaned] ?? null;
    }

    /**
     * @return array<string, string>
     */
    public static function options(): array
    {
        return array_combine(self::CANONICAL, self::CANONICAL);
    }

    public static function isYemen(?string $countryCode): bool
    {
        return strtoupper(trim((string) $countryCode)) === 'YE';
    }

    /**
     * Trim and normalize governorate names for Yemen without silently erasing
     * unknown values (so validation rejects them with a clear Arabic error).
     */
    public static function normalizeInput(mixed $value, ?string $countryCode): mixed
    {
        if (! is_string($value)) {
            return $value;
        }

        $trimmed = trim($value);

        if ($trimmed === '') {
            return null;
        }

        if (! self::isYemen($countryCode)) {
            return $trimmed;
        }

        return self::normalize($trimmed) ?? $trimmed;
    }

    /**
     * Reusable validation closure enforcing canonical Yemen governorates when
     * the country code is YE.
     */
    public static function rule(?string $countryCode, bool $enabled = true): \Closure
    {
        return static function (string $attribute, mixed $value, \Closure $fail) use ($countryCode, $enabled): void {
            if (! $enabled || ! self::isYemen($countryCode) || ! is_string($value)) {
                return;
            }

            $trimmed = trim($value);

            if ($trimmed === '') {
                return;
            }

            if (! in_array($trimmed, self::CANONICAL, true)) {
                $fail(self::INVALID_MESSAGE);
            }
        };
    }

    /**
     * Determine whether governorate validation should run on a location update.
     * Skips validation when neither country_code nor administrative_area changed
     * so legacy non-canonical values do not block unrelated edits.
     *
     * @param  array<string, mixed>  $input
     */
    public static function shouldValidateOnUpdate(
        array $input,
        ?string $existingCountryCode,
        ?string $existingAdministrativeArea,
    ): bool {
        $existingCountry = strtoupper(trim((string) $existingCountryCode));
        $incomingCountry = array_key_exists('country_code', $input)
            ? strtoupper(trim((string) $input['country_code']))
            : $existingCountry;

        if ($incomingCountry !== $existingCountry) {
            return true;
        }

        $existingArea = is_string($existingAdministrativeArea)
            ? (trim($existingAdministrativeArea) === '' ? null : trim($existingAdministrativeArea))
            : null;

        $incomingArea = array_key_exists('administrative_area', $input)
            ? (is_string($input['administrative_area'])
                ? (trim($input['administrative_area']) === '' ? null : trim($input['administrative_area']))
                : $input['administrative_area'])
            : $existingArea;

        return $incomingArea !== $existingArea;
    }

    private static function clean(string $value): string
    {
        $normalized = mb_strtolower(trim($value), 'UTF-8');

        // Remove Arabic diacritics and tatweel.
        $normalized = preg_replace('/[\x{0617}-\x{061A}\x{064B}-\x{0652}\x{0640}]/u', '', $normalized) ?? $normalized;

        // Normalize common Arabic character variants for strict comparison.
        $normalized = str_replace(
            ['أ', 'إ', 'آ', 'ٱ', 'ة', 'ى', '-', '_'],
            ['ا', 'ا', 'ا', 'ا', 'ه', 'ي', ' ', ' '],
            $normalized,
        );

        // Strip leading/trailing "محافظة" or "governorate".
        $normalized = preg_replace('/\b(محافظه|governorate)\b/u', ' ', $normalized) ?? $normalized;

        // Collapse repeated whitespace.
        $normalized = preg_replace('/\s+/u', ' ', $normalized) ?? $normalized;

        return trim($normalized);
    }
}
