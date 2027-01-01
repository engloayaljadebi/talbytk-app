<?php

/*
|--------------------------------------------------------------------------
| خدمة تعديل النشاط التجاري - BusinessUpdateService
|--------------------------------------------------------------------------
|
| المسؤوليات:
| - التحقق من أن المستخدم يستطيع تعديل النشاط.
| - تعديل البيانات الأساسية المسموح بها فقط.
| - إبقاء منطق التعديل خارج Controller.
| - إعادة تحميل العلاقات المطلوبة بعد التعديل.
|
| البيانات التي تعدلها هذه الخدمة:
| - name
| - legal_name
| - description
|
| لا تعدل هذه الخدمة:
| - status
| - capabilities
| - locations
| - contacts
|
| التحقق من الصلاحيات:
| يتم بواسطة BusinessAccessService.
|
*/

namespace App\Services\Business;

use App\Models\Business;
use App\Models\User;
use Illuminate\Support\Arr;
use Illuminate\Support\Facades\DB;

class BusinessUpdateService
{
    public function __construct(
        private readonly BusinessAccessService $businessAccessService,
    ) {}

    /**
     * تعديل البيانات الأساسية لنشاط تجاري.
     *
     * @param  array<string, mixed>  $data
     */
    public function update(
        User $user,
        string $businessId,
        array $data,
    ): Business {
        return DB::transaction(function () use ($user, $businessId, $data): Business {
            /*
             * التحقق أولًا من:
             *
             * - أن المستخدم نشط وغير محذوف.
             * - وجود عضوية active والنشاط التجاري active.
             * - امتلاك owner أو manager.
             */
            $this->businessAccessService->ensureCanUpdate(
                $user,
                $businessId,
            );

            /*
             * نقفل صف النشاط داخل المعاملة لمنع التحديث المتزامن
             * أو سباق تعطيل النشاط أثناء التعديل، ثم نعيد التحقق من الصلاحية.
             */
            $business = Business::query()
                ->whereKey($businessId)
                ->lockForUpdate()
                ->firstOrFail();

            $this->businessAccessService->ensureCanUpdate(
                $user,
                $businessId,
            );

            /*
             * UpdateBusinessRequest يضمن أن $data لا يحتوي
             * إلا على الحقول المسموح بها.
             */
            $attributes = Arr::only(
                $data,
                [
                    'name',
                    'legal_name',
                    'description',
                ],
            );

            if ($attributes !== []) {
                $business->fill($attributes);
                $business->save();
            }

            /*
             * نعيد تحميل العلاقات التي يحتاجها BusinessResource.
             *
             * مهم:
             * نحمل عضوية المستخدم الحالي فقط مع الأدوار النشطة فقط
             * لمنع تسريب عضوية مستخدم آخر أو أدوار معطلة.
             */
            $business->load([
                'locations',
                'contacts',
                'capabilities',
                'latestSupplierApproval',

                'memberships' => fn ($query) => $query
                    ->where('user_id', $user->id)
                    ->where('status', 'active')
                    ->whereNull('left_at')
                    ->with([
                        'roles' => fn ($rolesQuery) => $rolesQuery
                            ->where('business_roles.is_active', true),
                    ]),
            ]);

            return $business;
        }, 3);
    }
}
