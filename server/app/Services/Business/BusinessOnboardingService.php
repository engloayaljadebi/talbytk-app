<?php

/*
|--------------------------------------------------------------------------
| خدمة إنشاء النشاط التجاري - Business Onboarding
|--------------------------------------------------------------------------
|
| المسؤوليات:
| - إنشاء النشاط التجاري.
| - إنشاء الموقع الرئيسي للنشاط.
| - إنشاء وسيلة الاتصال الرئيسية.
| - إنشاء عضوية المستخدم المنشئ كمالك.
| - منح العضوية دور owner.
| - تفعيل قدرات النشاط مثل supplier و shop.
| - تنفيذ جميع العمليات داخل Database Transaction واحدة.
|
| قاعدة مهمة:
| إذا فشل أي جزء من عملية الإنشاء:
|
| Business
| Location
| Contact
| Membership
| Role
| Capabilities
|
| يتم التراجع عن جميع العمليات تلقائيًا بواسطة PostgreSQL.
|
*/

namespace App\Services\Business;

use App\Models\Business;
use App\Models\BusinessCapability;
use App\Models\BusinessMembership;
use App\Models\BusinessRole;
use App\Models\User;
use App\Models\VerificationEvent;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;
use RuntimeException;

class BusinessOnboardingService
{
    /**
     * إنشاء نشاط تجاري كامل للمستخدم الحالي.
     *
     * @param  array<string, mixed>  $data
     */
    public function __construct(
        private readonly BusinessCategorySelectionService $categorySelection,
    ) {}

    public function create(User $user, array $data, bool $registration = false): Business
    {
        return DB::transaction(function () use ($user, $data, $registration): Business {
            // Serialize concurrent business creation / membership attempts per user.
            User::query()->whereKey($user->id)->lockForUpdate()->firstOrFail();

            $hasCurrentMembership = BusinessMembership::query()
                ->where('user_id', $user->id)
                ->where('status', '!=', 'left')
                ->whereNull('left_at')
                ->exists();

            if ($hasCurrentMembership) {
                throw ValidationException::withMessages([
                    'business' => 'لا يمكن إنشاء نشاط تجاري جديد أثناء وجود عضوية نشطة أو موقوفة في نشاط آخر.',
                ]);
            }

            $categories = $this->categorySelection->validate($data['category_ids'] ?? [], $registration);

            /*
             * ------------------------------------------------------------
             * 1. إنشاء الهوية الأساسية للنشاط
             * ------------------------------------------------------------
             *
             * لا نخزن هنا:
             * - العنوان.
             * - الهاتف.
             * - نوع المورد/المتجر.
             *
             * لكل معلومة جدولها المتخصص.
             */
            $business = Business::query()->create([
                'name' => $data['name'],
                'legal_name' => $data['legal_name'] ?? null,
                'description' => $data['description'] ?? null,
                'status' => 'active',
            ]);

            /*
             * ------------------------------------------------------------
             * 2. إنشاء الموقع الرئيسي
             * ------------------------------------------------------------
             */
            $business->categories()->attach($categories->modelKeys());

            $locationData = $data['location'];

            $business->locations()->create([
                'name' => $locationData['name'],
                'type' => $locationData['type'],
                'timezone' => $locationData['timezone'],
                'country_code' => $locationData['country_code'],
                'administrative_area' => $locationData['administrative_area'] ?? null,
                'locality' => $locationData['locality'] ?? null,
                'district' => $locationData['district'] ?? null,
                'street_address' => $locationData['street_address'] ?? null,
                'address_notes' => $locationData['address_notes'] ?? null,
                'latitude' => $locationData['latitude'] ?? null,
                'longitude' => $locationData['longitude'] ?? null,

                /*
                 * أول موقع يتم إنشاؤه أثناء onboarding
                 * هو الموقع الرئيسي تلقائيًا.
                 */
                'is_primary' => true,

                'status' => 'active',
            ]);

            /*
             * ------------------------------------------------------------
             * 3. إنشاء وسيلة الاتصال العامة الرئيسية
             * ------------------------------------------------------------
             *
             * نستخدم business_id فقط.
             *
             * لا نربطها بالموقع الرئيسي لأن هذه الوسيلة
             * تمثل النشاط التجاري كاملًا.
             */
            $contactData = $data['contact'] ?? null;

            if (
                is_array($contactData)
                && isset($contactData['type'], $contactData['value'])
            ) {
                $business->contacts()->create([
                    'type' => $contactData['type'],
                    'value' => $contactData['value'],
                    'label' => $contactData['label'] ?? null,
                    'is_primary' => true,
                    'verified_at' => null,
                ]);
            }

            /*
             * ------------------------------------------------------------
             * 4. إنشاء عضوية مالك النشاط
             * ------------------------------------------------------------
             *
             * لا نخزن owner داخل business_memberships؛
             * العضوية والأدوار منفصلان حسب التصميم.
             */
            $membership = $business->memberships()->create([
                'user_id' => $user->id,
                'status' => 'active',
                'joined_at' => now(),
                'left_at' => null,
            ]);

            /*
             * ------------------------------------------------------------
             * 5. منح المالك دور owner
             * ------------------------------------------------------------
             *
             * نتأكد كذلك أن الدور المرجعي موجود ومفعّل.
             */
            $ownerRoleExists = BusinessRole::query()
                ->where('code', 'owner')
                ->where('is_active', true)
                ->exists();

            if (! $ownerRoleExists) {
                throw new RuntimeException(
                    'The required business owner role is not configured.',
                );
            }

            /*
             * assigned_by_membership_id = null
             *
             * لأن هذه أول عضوية في النشاط،
             * والنظام نفسه هو من يمنح الدور الأول.
             */
            $membership->roles()->attach('owner', [
                'assigned_by_membership_id' => null,
                'assigned_at' => now(),
            ]);

            /*
             * ------------------------------------------------------------
             * 6. إنشاء طلبات الاعتماد اليدوي للقدرات المطلوبة فقط
             *    (دون تفعيل القدرات التجارية)
             * ------------------------------------------------------------
             *
             * لا يتم تفعيل supplier أو shop عند إنشاء النشاط.
             * تُنشأ طلبات التحقق بحالة pending للقدرات المطلوبة فقط
             * مع حدث أولي في verification_events، ولا تُفعّل القدرة
             * التجارية إلا بعد قرار approved اليدوي.
             */
            $approvalTypesByCapability = [
                'supplier' => 'supplier_approval',
                'shop' => 'shop_approval',
            ];

            $requestedCapabilities = array_values(array_unique(array_map(
                static fn (mixed $code): string => strtolower(trim((string) $code)),
                is_array($data['capabilities'] ?? null) ? $data['capabilities'] : [],
            )));

            if ($requestedCapabilities === []) {
                throw new RuntimeException(
                    'At least one business capability is required.'
                );
            }

            $commercialCapabilities = [];

            foreach ($requestedCapabilities as $capabilityCode) {
                if (! array_key_exists($capabilityCode, $approvalTypesByCapability)) {
                    throw new RuntimeException(
                        "Unsupported business capability for onboarding: {$capabilityCode}"
                    );
                }

                $commercialCapabilities[$capabilityCode] = $approvalTypesByCapability[$capabilityCode];
            }

            $now = now();

            foreach ($commercialCapabilities as $capabilityCode => $verificationType) {
                $capabilityIsAvailable = BusinessCapability::query()
                    ->where('code', $capabilityCode)
                    ->whereNull('retired_at')
                    ->exists();

                if (! $capabilityIsAvailable) {
                    throw new RuntimeException(
                        "Required business capability is unavailable: {$capabilityCode}"
                    );
                }

                $typeIsAvailable = DB::table('verification_types')
                    ->where('code', $verificationType)
                    ->where('subject_kind', 'business')
                    ->whereNull('retired_at')
                    ->exists();

                if (! $typeIsAvailable) {
                    throw new RuntimeException(
                        "Required business approval type is unavailable: {$verificationType}"
                    );
                }

                $verification = $business->verifications()->create([
                    'verification_type_code' => $verificationType,
                    'requested_by_user_id' => $user->id,
                    'status' => 'pending',
                    'requested_at' => $now,
                    'reviewed_by_user_id' => null,
                    'reviewed_at' => null,
                    'revoked_at' => null,
                    'review_note' => null,
                ]);

                VerificationEvent::query()->create([
                    'verification_id' => $verification->id,
                    'actor_user_id' => $user->id,
                    'from_status' => null,
                    'to_status' => 'pending',
                    'note' => 'Business onboarding approval requested',
                    'created_at' => $now,
                ]);
            }

            /*
             * ------------------------------------------------------------
             * 7. تحميل العلاقات المطلوبة لاستجابة API
             * ------------------------------------------------------------
             *
             * نعيد نفس النشاط بعد تحميل:
             *
             * - الموقع الرئيسي.
             * - الاتصال الرئيسي.
             * - العضوية.
             * - دور المالك.
             * - القدرات.
             */
            return $business->load([
                'locations',
                'contacts',
                'capabilities',
                'categories',
                'latestSupplierApproval',
                'memberships.roles' => fn ($query) => $query
                    ->where('business_roles.is_active', true),
            ]);
        });
    }
}
