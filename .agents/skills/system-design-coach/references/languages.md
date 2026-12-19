# Supported Languages (`designed-to-scale.vercel.app`)

`designed-to-scale.vercel.app` natively supports **21 languages**. Passing `?lang=<code>` before the hash (`#/<lesson-id>/1`) loads the interactive lesson directly in that language (including automatic RTL layout for Arabic and Hebrew).

## Verified Language Table

| Language | Code | URL prefix | Direction |
|---|---|---|---|
| English *(default)* | `en` | `https://designed-to-scale.vercel.app/#/` | LTR |
| العربية (Arabic) | `ar` | `https://designed-to-scale.vercel.app/?lang=ar#/` | RTL |
| Español (Spanish) | `es` | `https://designed-to-scale.vercel.app/?lang=es#/` | LTR |
| Português (Portuguese) | `pt` | `https://designed-to-scale.vercel.app/?lang=pt#/` | LTR |
| Français (French) | `fr` | `https://designed-to-scale.vercel.app/?lang=fr#/` | LTR |
| Italiano (Italian) | `it` | `https://designed-to-scale.vercel.app/?lang=it#/` | LTR |
| Deutsch (German) | `de` | `https://designed-to-scale.vercel.app/?lang=de#/` | LTR |
| Nederlands (Dutch) | `nl` | `https://designed-to-scale.vercel.app/?lang=nl#/` | LTR |
| Polski (Polish) | `pl` | `https://designed-to-scale.vercel.app/?lang=pl#/` | LTR |
| Türkçe (Turkish) | `tr` | `https://designed-to-scale.vercel.app/?lang=tr#/` | LTR |
| Bahasa Indonesia | `id` | `https://designed-to-scale.vercel.app/?lang=id#/` | LTR |
| Tiếng Việt (Vietnamese) | `vi` | `https://designed-to-scale.vercel.app/?lang=vi#/` | LTR |
| Ελληνικά (Greek) | `el` | `https://designed-to-scale.vercel.app/?lang=el#/` | LTR |
| Українська (Ukrainian) | `uk` | `https://designed-to-scale.vercel.app/?lang=uk#/` | LTR |
| Русский (Russian) | `ru` | `https://designed-to-scale.vercel.app/?lang=ru#/` | LTR |
| 简体中文 (Simplified Chinese) | `zh-Hans` | `https://designed-to-scale.vercel.app/?lang=zh-Hans#/` | LTR |
| 繁體中文 (Traditional Chinese) | `zh-Hant` | `https://designed-to-scale.vercel.app/?lang=zh-Hant#/` | LTR |
| 日本語 (Japanese) | `ja` | `https://designed-to-scale.vercel.app/?lang=ja#/` | LTR |
| 한국어 (Korean) | `ko` | `https://designed-to-scale.vercel.app/?lang=ko#/` | LTR |
| हिन्दी (Hindi) | `hi` | `https://designed-to-scale.vercel.app/?lang=hi#/` | LTR |
| עברית (Hebrew) | `he` | `https://designed-to-scale.vercel.app/?lang=he#/` | RTL |

## Fallback Rule

- For English, omit `?lang=en` and link `https://designed-to-scale.vercel.app/#/<lesson-id>/1`.
- For any language **not** listed above, reply in the user's language and link the default English URL. Never guess or invent a `lang` query code.
