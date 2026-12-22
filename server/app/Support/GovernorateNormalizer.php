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
