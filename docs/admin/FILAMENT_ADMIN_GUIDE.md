# دليل لوحة الإدارة المركزية — طلبيتك (Filament 5)

## 1. نظرة معمارية عامة

- **الإطار:** Laravel `13.24.0` + Filament `v5.10.2` + Livewire `v4.4.7`.
- **المسار:** `/admin` (حارس `web`، تسجيل دخول عبر `AdminLogin` باسم المستخدم وكلمة المرور للحسابات `active` فقط).
- **اللغة واتجاه الواجهة:** العربية (`ar`) مع RTL تلقائياً عبر Middleware خاص باللوحة (`SetAdminLocale`) حتى لا تتأثر استجابات Flutter API أو تصدير OpenAPI.
- **نطاق التنفيذ:** لوحة إدارة مركزية للمنصة فوق البنية الحقيقية الحالية، دون أي تعديل على قاعدة البيانات أو تطبيق Flutter أو نظام الحضور والانصراف.

## 2. خريطة موارد Filament

| المجموعة | المورد | الصلاحية الأساسية | العمليات |
| :--- | :--- | :--- | :--- |
| المستخدمون والاعتمادات | `UserResource` | `manageUsers` | قائمة، بحث، فلترة بالحالة، عرض تفاصيل، تعديل بيانات أساسية (`AdminUserUpdateService`)، إنشاء حساب ونشاط (`AdminUserCreationService`) |
| المستخدمون والاعتمادات | `VerificationResource` | `reviewSupplierApprovals` | قائمة، عداد Badge للطلبات المعلقة، فلترة بالحالة والنوع، مراجعة/موافقة/رفض (`SupplierApprovalReviewService`) |
| الأنشطة والتجارة | `BusinessResource` | `viewBusinesses` | عرض وتدقيق الأنشطة التجارية + RelationManagers (`Locations`, `Contacts`, `Memberships`, `Verifications`) |
| الأنشطة والتجارة | `ProductResource` | `viewProducts` / `moderateProducts` | عرض وتدقيق المنتجات + إخفاء/إظهار آمن عبر `AdminProductModerationService` (`lockForUpdate` + `expected_version`) |
| الأنشطة والتجارة | `BusinessCategoryResource` | `manageBusinessCategories` | عرض، فلترة الحالة والأب، عداد الأنشطة المرتبطة، إنشاء/تعديل/نقل عبر `BusinessCategoryManagementService` |
| الطلبات والعمليات | `OrderResource` | `viewOrders` | عرض وتدقيق الطلبات مع الحالة الإجمالية (`OrderAggregateStatusResolver`) + RelationManagers (`Items`, `Recipients`) |

## 3. مصفوفة الصلاحيات (Gates)

تم تعريف الصلاحيات التالية في `AppServiceProvider`:
`viewUsers`, `manageUsers`, `suspendUsers`, `viewBusinesses`, `manageBusinesses`, `manageBusinessLocations`, `manageBusinessMemberships`, `viewVerifications`, `reviewSupplierApprovals`, `revokeSupplierApprovals`, `viewProducts`, `moderateProducts`, `viewOrders`, `manageOrderDisputes`, `viewReports`, `viewPrivateDocuments`, `manageBusinessCategories`, `managePlatformAdmins`, `viewAuditLogs`.

وتم تحديث `User::canAccessPanel()` ليتحقق من جميع صلاحيات دخول اللوحة بدلاً من صلاحيتين فقط.

> **ملاحظة مهمة حول قاعدة البيانات:** جدول `platform_role_assignments` يحتوي على قيد PostgreSQL:
> `CHECK (role_code = 'platform_admin')`
> لذلك تشير جميع الـ Gates حالياً إلى دور `platform_admin` النشط. لفصل الأدوار (`super_admin`, `support`, `reviewer`, ...) يلزم Migration موافق عليه لتوسيع القيد.

## 4. حماية الوثائق الخاصة

- **الخدمة:** `PrivateUserAssetStorage` (تشفير `Crypt::encryptString` على قرص `talbytk_private`).
- **المسارات المحمية:**
  - `GET /admin/private-assets/users/{user}/{asset}` (`profile-photo`, `identity-front`, `identity-back`)
  - `GET /admin/private-assets/businesses/{business}/logo`
- محمية بـ `auth:web` + `can:viewPrivateDocuments` وتعيد `Cache-Control: no-store, private` و`X-Content-Type-Options: nosniff` دون كشف مسارات التخزين.

## 5. مقترحات تتطلب موافقة قبل تعديل قاعدة البيانات

1. **فصل أدوار مسؤولي المنصة:** توسيع قيد `platform_role_assignments_allowed_role_check` (وإنشاء Eloquent Model له) لإضافة أدوار مثل `super_admin`, `user_manager`, `approval_reviewer`, `moderator`, `support`, `reports_viewer`.
2. **سجل التدقيق (`audit_logs`):** إنشاء جدول مستقل يسجل (`actor_user_id`, `action`, `target_type`, `target_id`, `reason`, `changes_json`, `ip_address`, `user_agent`, `created_at`) مع منع تسجيل كلمات المرور أو التوكنات.
3. **حسم سياسة اعتماد الأنشطة التجارية:** يوجد تعارض قائم بين الاعتماد التلقائي في `BusinessOnboardingService` / `AdminSupplierCreationService` ونصوص المراجعة اليدوية في `ManageUsers.php`.

## 6. التشغيل والاختبارات

عند تشغيل PostgreSQL محلياً لقاعدة `talbytk_testing`:

```powershell
cd server
php artisan test tests/Feature/Platform
```

## 7. التوافق مع النشر (Docker / Render)

- `SetAdminLocale` يضبط العربية داخل `/admin` فقط دون تغيير `APP_LOCALE` العام.
- `render.yaml` يستخدم `SESSION_DRIVER=database`, `SESSION_SECURE_COOKIE=true`, `DB_SSLMODE=require`, وفصل دِلوَي التخزين العام والخاص في `start-render.sh`.
- يُوصى لاحقاً بتفعيل `SESSION_ENCRYPT=true` والانتقال من `QUEUE_CONNECTION=sync` عند نمو حجم الإشعارات، وإضافة 2FA أو تقييد وصول لـ `/admin`.
