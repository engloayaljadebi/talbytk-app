<?php

declare(strict_types=1);

namespace Tests\Unit\Support;

use App\Support\GovernorateNormalizer;
use Illuminate\Support\Facades\Validator;
use Tests\TestCase;

final class GovernorateNormalizerTest extends TestCase
{
    public function test_normalizes_arabic_and_english_aliases_and_keeps_sanaa_distinct(): void
    {
        $this->assertSame('أمانة العاصمة', GovernorateNormalizer::normalize('امانه العاصمه'));
        $this->assertSame('أمانة العاصمة', GovernorateNormalizer::normalize('Amanat Al Asimah'));
        $this->assertSame('صنعاء', GovernorateNormalizer::normalize('محافظة صنعاء'));
        $this->assertSame('صنعاء', GovernorateNormalizer::normalize("Sana'a Governorate"));
        $this->assertNotSame(
            GovernorateNormalizer::normalize('أمانة العاصمة'),
            GovernorateNormalizer::normalize('صنعاء'),
        );
        $this->assertSame('تعز', GovernorateNormalizer::normalize('Taiz'));
        $this->assertSame('الحديدة', GovernorateNormalizer::normalize('محافظة الحديده'));
        $this->assertSame('سقطرى', GovernorateNormalizer::normalize('ارخبيل سقطري'));
        $this->assertNull(GovernorateNormalizer::normalize('محافظة وهمية'));
    }

    public function test_normalize_input_preserves_unknown_value_for_yemen_and_does_not_clear_silently(): void
    {
        $this->assertSame('تعز', GovernorateNormalizer::normalizeInput('محافظة تعز', 'YE'));
        $this->assertSame('محافظة غير معروفة', GovernorateNormalizer::normalizeInput(' محافظة غير معروفة ', 'YE'));
        $this->assertSame('الرياض', GovernorateNormalizer::normalizeInput(' الرياض ', 'SA'));
        $this->assertNull(GovernorateNormalizer::normalizeInput('   ', 'YE'));
    }

    public function test_validation_rule_rejects_unknown_value_for_yemen_with_arabic_error(): void
    {
        $validator = Validator::make(
            ['administrative_area' => GovernorateNormalizer::normalizeInput('اسم غير معروف', 'YE')],
            ['administrative_area' => ['nullable', 'string', GovernorateNormalizer::rule('YE')]],
        );

        $this->assertTrue($validator->fails());
        $this->assertSame(
            GovernorateNormalizer::INVALID_MESSAGE,
            $validator->errors()->first('administrative_area'),
        );
    }

    public function test_validation_rule_allows_canonical_yemen_and_arbitrary_non_yemen_values(): void
    {
        $yeValidator = Validator::make(
            ['administrative_area' => GovernorateNormalizer::normalizeInput('امانة العاصمة', 'YE')],
            ['administrative_area' => ['nullable', 'string', GovernorateNormalizer::rule('YE')]],
        );
        $this->assertFalse($yeValidator->fails());

        $saValidator = Validator::make(
            ['administrative_area' => GovernorateNormalizer::normalizeInput('الرياض', 'SA')],
            ['administrative_area' => ['nullable', 'string', GovernorateNormalizer::rule('SA')]],
        );
        $this->assertFalse($saValidator->fails());
    }

    public function test_should_validate_on_update_skips_unchanged_legacy_value(): void
    {
        $this->assertFalse(
            GovernorateNormalizer::shouldValidateOnUpdate(
                ['name' => 'اسم فرع محدث'],
                'YE',
                'قيمة قديمة غير معتمدة',
            ),
        );

        $this->assertFalse(
            GovernorateNormalizer::shouldValidateOnUpdate(
                ['name' => 'اسم فرع محدث', 'administrative_area' => 'قيمة قديمة غير معتمدة'],
                'YE',
                'قيمة قديمة غير معتمدة',
            ),
        );

        $this->assertTrue(
            GovernorateNormalizer::shouldValidateOnUpdate(
                ['administrative_area' => 'قيمة جديدة غير معروفة'],
                'YE',
                'قيمة قديمة غير معتمدة',
            ),
        );

        $this->assertTrue(
            GovernorateNormalizer::shouldValidateOnUpdate(
                ['country_code' => 'YE'],
                'SA',
                'الرياض',
            ),
        );
    }
}
