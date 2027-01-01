<?php

declare(strict_types=1);

namespace App\Services\Platform;

use App\Models\Business;
use App\Models\BusinessContact;
use App\Models\BusinessLocation;
use App\Models\BusinessMembership;
use App\Models\BusinessRole;
use App\Models\User;
use App\Support\ContactValueNormalizer;
use App\Support\GovernorateNormalizer;
use App\Support\Platform\PlatformActionContext;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Support\Arr;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Validator;
use Illuminate\Validation\Rule;
use Illuminate\Validation\ValidationException;
use Throwable;

/**
 * Platform-level business management service using PlatformActionContext.
 *
 * Enforces:
 * - Strict context.businessId === target business.id matching.
 * - Strict context.ability === required permission matching.
 * - Consistent lock ordering: parent `businesses` row first, then child rows.
 * - Last active `owner` protection inside the business lock.
 * - Primary location must remain active and cannot be deactivated directly.
 * - Contact normalization and format validation via ContactValueNormalizer.
 * - Full append-only audit trail without forging any business membership.
 */
final class AdminBusinessManagementService
{
    /** @var list<string> */
    private const LOCATION_MUTABLE_FIELDS = [
        'name',
        'type',
        'timezone',
        'country_code',
        'administrative_area',
        'locality',
        'district',
        'street_address',
        'address_notes',
        'latitude',
        'longitude',
        'status',
    ];

    public function __construct(
        private readonly PlatformPermissionResolver $permissions,
        private readonly AdminAuditLogService $audit,
    ) {}

    /** @param array<string, mixed> $input */
    public function updateBusiness(PlatformActionContext $context, Business $target, array $input): Business
    {
        return $this->runAudited(
            $context,
            $target,
            'manage_businesses',
            'business.updated',
            Business::class,
            (string) $target->id,
            function () use ($context, $target, $input): Business {
                $business = Business::query()->whereKey($target->id)->lockForUpdate()->firstOrFail();

                $data = Validator::make($input, [
                    'name' => ['required', 'string', 'min:2', 'max:200'],
                    'legal_name' => ['nullable', 'string', 'max:250'],
                    'description' => ['nullable', 'string', 'max:5000'],
                ])->validate();

                $before = $business->only(['name', 'legal_name', 'description']);
                $business->fill($data)->save();

                $this->audit->record(
                    actor: $context->actor,
                    action: 'business.updated',
                    targetType: Business::class,
                    targetId: (string) $business->id,
                    outcome: 'succeeded',
                    reason: $context->reason,
                    changes: ['before' => $before, 'after' => $business->only(['name', 'legal_name', 'description'])],
                    allowedKeys: ['name', 'legal_name', 'description'],
                    businessId: (string) $business->id,
                );

                return $business->refresh();
            },
        );
    }

    public function setBusinessStatus(PlatformActionContext $context, Business $target, string $status): Business
    {
        $reason = trim((string) $context->reason);

        if ($reason === '') {
            throw ValidationException::withMessages(['reason' => 'سبب تغيير حالة النشاط مطلوب.']);
        }

        Validator::make(['status' => $status], [
            'status' => ['required', Rule::in(['active', 'suspended', 'closed'])],
        ])->validate();

        return $this->runAudited(
            $context,
            $target,
            'manage_businesses',
            'business.status_changed',
            Business::class,
            (string) $target->id,
            function () use ($context, $target, $status, $reason): Business {
                $business = Business::query()->whereKey($target->id)->lockForUpdate()->firstOrFail();

                if ($business->status === $status) {
                    return $business;
                }

                $before = $business->status;
                $business->status = $status;
                $business->save();

                $this->audit->record(
                    actor: $context->actor,
                    action: 'business.status_changed',
                    targetType: Business::class,
                    targetId: (string) $business->id,
                    outcome: 'succeeded',
                    reason: $reason,
                    changes: ['before' => ['status' => $before], 'after' => ['status' => $status]],
                    allowedKeys: ['status'],
                    businessId: (string) $business->id,
                );

                return $business->refresh();
            },
        );
    }

    /** @param array<string, mixed> $input */
    public function createLocation(PlatformActionContext $context, Business $business, array $input): BusinessLocation
    {
        return $this->runAudited(
            $context,
            $business,
            'manage_business_locations',
            'business_location.created',
            BusinessLocation::class,
            null,
            function () use ($context, $business, $input): BusinessLocation {
                $lockedBusiness = Business::query()->whereKey($business->id)->lockForUpdate()->firstOrFail();

                $data = $this->validateLocationInput($input, creating: true);
                $attributes = Arr::only($data, self::LOCATION_MUTABLE_FIELDS);
                $attributes['business_id'] = $lockedBusiness->id;
                $attributes['is_primary'] = false;
                $attributes['status'] ??= 'active';

                $location = BusinessLocation::query()->create($attributes);

                $this->audit->record(
                    actor: $context->actor,
                    action: 'business_location.created',
                    targetType: BusinessLocation::class,
                    targetId: (string) $location->id,
                    outcome: 'succeeded',
                    reason: $context->reason,
                    changes: ['after' => $location->only(['name', 'type', 'country_code', 'administrative_area', 'locality', 'status'])],
                    allowedKeys: ['name', 'type', 'country_code', 'administrative_area', 'locality', 'status'],
                    businessId: (string) $lockedBusiness->id,
                );

                return $location;
            },
        );
    }

    /** @param array<string, mixed> $input */
    public function updateLocation(PlatformActionContext $context, Business $business, BusinessLocation $target, array $input): BusinessLocation
    {
        return $this->runAudited(
            $context,
            $business,
            'manage_business_locations',
            'business_location.updated',
            BusinessLocation::class,
            (string) $target->id,
            function () use ($context, $business, $target, $input): BusinessLocation {
                // Consistent lock ordering: parent business row FIRST.
                Business::query()->whereKey($business->id)->lockForUpdate()->firstOrFail();

                $location = BusinessLocation::query()
                    ->whereKey($target->id)
                    ->where('business_id', $business->id)
                    ->lockForUpdate()
                    ->firstOrFail();

                $data = $this->validateLocationInput($input, creating: false, existing: $location);
                $attributes = Arr::only($data, self::LOCATION_MUTABLE_FIELDS);

                if ($location->is_primary && ($attributes['status'] ?? $location->status) !== 'active') {
                    throw ValidationException::withMessages([
                        'status' => 'لا يمكن تعطيل الموقع الرئيسي قبل تعيين موقع نشط آخر كموقع رئيسي.',
                    ]);
                }

                $before = $location->only(array_keys($attributes));
                if ($attributes !== []) {
                    $location->fill($attributes)->save();
                }

                $this->audit->record(
                    actor: $context->actor,
                    action: 'business_location.updated',
                    targetType: BusinessLocation::class,
                    targetId: (string) $location->id,
                    outcome: 'succeeded',
                    reason: $context->reason,
                    changes: ['before' => $before, 'after' => $location->only(array_keys($attributes))],
                    allowedKeys: self::LOCATION_MUTABLE_FIELDS,
                    businessId: (string) $business->id,
                );

                return $location->refresh();
            },
        );
    }

    public function setPrimaryLocation(PlatformActionContext $context, Business $business, BusinessLocation $target): BusinessLocation
    {
        return $this->runAudited(
            $context,
            $business,
            'manage_business_locations',
            'business_location.set_primary',
            BusinessLocation::class,
            (string) $target->id,
            function () use ($context, $business, $target): BusinessLocation {
                Business::query()->whereKey($business->id)->lockForUpdate()->firstOrFail();

                $location = BusinessLocation::query()
                    ->whereKey($target->id)
                    ->where('business_id', $business->id)
                    ->lockForUpdate()
                    ->firstOrFail();

                if ($location->status !== 'active') {
                    throw ValidationException::withMessages([
                        'status' => 'لا يمكن تعيين موقع غير نشط كموقع رئيسي.',
                    ]);
                }

                if ($location->is_primary) {
                    return $location;
                }

                $previousPrimaryId = BusinessLocation::query()
                    ->where('business_id', $business->id)
                    ->where('is_primary', true)
                    ->value('id');

                BusinessLocation::query()
                    ->where('business_id', $business->id)
                    ->where('is_primary', true)
                    ->update(['is_primary' => false]);

                $location->is_primary = true;
                $location->save();

                $this->audit->record(
                    actor: $context->actor,
                    action: 'business_location.set_primary',
                    targetType: BusinessLocation::class,
                    targetId: (string) $location->id,
                    outcome: 'succeeded',
                    reason: $context->reason,
                    changes: [
                        'before' => ['primary_location_id' => $previousPrimaryId],
                        'after' => ['primary_location_id' => (string) $location->id, 'is_primary' => true],
                    ],
                    allowedKeys: ['primary_location_id', 'is_primary'],
                    businessId: (string) $business->id,
                );

                return $location->refresh();
            },
        );
    }

    /** @param array<string, mixed> $input */
    public function addContact(PlatformActionContext $context, Business $business, array $input): BusinessContact
    {
        return $this->runAudited(
            $context,
            $business,
            'manage_businesses',
            'business_contact.created',
            BusinessContact::class,
            null,
            function () use ($context, $business, $input): BusinessContact {
                Business::query()->whereKey($business->id)->lockForUpdate()->firstOrFail();

                $type = strtolower(trim((string) ($input['type'] ?? '')));
                $rawValue = $input['value'] ?? null;
                $normalizedValue = in_array($type, ['phone', 'whatsapp', 'email', 'website'], true)
                    ? ContactValueNormalizer::contact($type, $rawValue)
                    : trim((string) $rawValue);

                $valueRules = match ($type) {
                    'phone', 'whatsapp' => ['regex:/^\+[1-9]\d{7,14}$/'],
                    'email' => ['email:rfc'],
                    'website' => ['url:http,https'],
                    default => [],
                };

                $data = Validator::make([
                    'type' => $type,
                    'value' => $normalizedValue,
                    'label' => isset($input['label']) ? (trim((string) $input['label']) ?: null) : null,
                ], [
                    'type' => ['required', Rule::in(['phone', 'whatsapp', 'email', 'website'])],
                    'value' => ['required', 'string', 'max:500', ...$valueRules],
                    'label' => ['nullable', 'string', 'max:120'],
                ])->validate();

                $contact = BusinessContact::query()->create([
                    'business_id' => $business->id,
                    'business_location_id' => null,
                    'type' => $data['type'],
                    'value' => $data['value'],
                    'label' => $data['label'],
                    'is_primary' => false,
                ]);

                $this->audit->record(
                    actor: $context->actor,
                    action: 'business_contact.created',
                    targetType: BusinessContact::class,
                    targetId: (string) $contact->id,
                    outcome: 'succeeded',
                    reason: $context->reason,
                    changes: ['after' => $contact->only(['type', 'label', 'is_primary'])],
                    allowedKeys: ['type', 'label', 'is_primary'],
                    businessId: (string) $business->id,
                );

                return $contact;
            },
        );
    }

    /** @param list<string> $roleCodes */
    public function updateMembership(
        PlatformActionContext $context,
        Business $business,
        BusinessMembership $target,
        string $status,
        array $roleCodes,
    ): BusinessMembership {
        $reason = trim((string) $context->reason);

        if ($reason === '') {
            throw ValidationException::withMessages(['reason' => 'سبب تعديل العضوية مطلوب.']);
        }

        Validator::make(['status' => $status, 'role_codes' => $roleCodes], [
            'status' => ['required', Rule::in(['active', 'suspended', 'left'])],
            'role_codes' => ['required', 'array', 'min:1'],
            'role_codes.*' => ['required', 'string', 'distinct'],
        ])->validate();

        return $this->runAudited(
            $context,
            $business,
            'manage_business_memberships',
            'business_membership.updated',
            BusinessMembership::class,
            (string) $target->id,
            function () use ($context, $business, $target, $status, $roleCodes, $reason): BusinessMembership {
                // Consistent lock ordering: parent business row FIRST.
                Business::query()->whereKey($business->id)->lockForUpdate()->firstOrFail();

                $membership = BusinessMembership::query()
                    ->whereKey($target->id)
                    ->where('business_id', $business->id)
                    ->lockForUpdate()
                    ->firstOrFail();

                $validRoles = BusinessRole::query()
                    ->whereIn('code', $roleCodes)
                    ->where('is_active', true)
                    ->pluck('code')
                    ->all();

                if (count($validRoles) !== count(array_unique($roleCodes))) {
                    throw ValidationException::withMessages(['role_codes' => 'تحتوي القائمة على أدوار تجارية غير نشطة أو غير معروفة.']);
                }

                $beforeStatus = $membership->status;
                $beforeRoles = $membership->roles()
                    ->where('business_roles.is_active', true)
                    ->pluck('business_roles.code')
                    ->all();

                // Enforce single current (active or suspended) business per user.
                if ($status !== 'left') {
                    User::query()
                        ->whereKey($membership->user_id)
                        ->lockForUpdate()
                        ->first();

                    $hasOtherCurrentMembership = BusinessMembership::query()
                        ->where('user_id', $membership->user_id)
                        ->whereKeyNot($membership->id)
                        ->where('status', '!=', 'left')
                        ->whereNull('left_at')
                        ->exists();

                    if ($hasOtherCurrentMembership) {
                        throw ValidationException::withMessages([
                            'status' => 'لا يمكن تفعيل أو إبقاء هذه العضوية لأن المستخدم مرتبط بعضوية نشطة أو موقوفة في نشاط آخر.',
                        ]);
                    }
                }

                // Protect the last active owner from suspension/removal or role stripping.
                $wasActiveOwner = $beforeStatus === 'active' && in_array('owner', $beforeRoles, true);
                $remainsActiveOwner = $status === 'active' && in_array('owner', $validRoles, true);

                // Prevent granting/transferring active ownership to a suspended, disabled, or soft-deleted user.
                if ($remainsActiveOwner && ! $wasActiveOwner) {
                    $targetUser = User::query()
                        ->whereKey($membership->user_id)
                        ->lockForUpdate()
                        ->first();

                    if ($targetUser === null || $targetUser->status !== 'active') {
                        throw ValidationException::withMessages([
                            'role_codes' => 'لا يمكن منح أو نقل ملكية النشاط إلى مستخدم غير نشط أو محذوف.',
                        ]);
                    }
                }

                if ($wasActiveOwner && ! $remainsActiveOwner) {
                    $otherActiveOwners = BusinessMembership::query()
                        ->where('business_id', $business->id)
                        ->whereKeyNot($membership->id)
                        ->where('status', 'active')
                        ->whereNull('left_at')
                        ->whereHas('user', fn ($q) => $q
                            ->where('status', 'active'))
                        ->whereHas('roles', fn ($q) => $q
                            ->where('business_roles.code', 'owner')
                            ->where('business_roles.is_active', true))
                        ->count();

                    if ($otherActiveOwners === 0) {
                        throw ValidationException::withMessages([
                            'role_codes' => 'لا يمكن تعطيل أو إزالة دور المالك من آخر مالك نشط للنشاط التجاري.',
                        ]);
                    }
                }

                $membership->status = $status;
                $membership->left_at = $status === 'left' ? ($membership->left_at ?? now()) : null;
                $membership->save();

                // assigned_by_membership_id stays null: admin acts via platform authority, never forging a membership.
                $syncData = [];
                $now = now();
                foreach ($validRoles as $code) {
                    $syncData[$code] = [
                        'assigned_by_membership_id' => null,
                        'assigned_at' => $now,
                    ];
                }
                $membership->roles()->sync($syncData);

                $this->audit->record(
                    actor: $context->actor,
                    action: 'business_membership.updated',
                    targetType: BusinessMembership::class,
                    targetId: (string) $membership->id,
                    outcome: 'succeeded',
                    reason: $reason,
                    changes: [
                        'before' => ['status' => $beforeStatus, 'roles' => $beforeRoles],
                        'after' => ['status' => $status, 'roles' => $validRoles],
                    ],
                    allowedKeys: ['status', 'roles'],
                    businessId: (string) $business->id,
                );

                return $membership->refresh()->load([
                    'roles' => fn ($query) => $query
                        ->where('business_roles.is_active', true),
                ]);
            },
        );
    }

    /**
     * @template T
     *
     * @param  callable(): T  $callback
     * @return T
     */
    private function runAudited(
        PlatformActionContext $context,
        Business $targetBusiness,
        string $requiredPermission,
        string $auditAction,
        string $targetType,
        ?string $targetId,
        callable $callback,
    ): mixed {
        try {
            return DB::transaction(function () use ($context, $targetBusiness, $requiredPermission, $callback): mixed {
                if ((string) $context->businessId !== (string) $targetBusiness->id) {
                    throw new AuthorizationException('سياق العملية لا يطابق النشاط التجاري المستهدف.');
                }

                if ($context->ability !== $requiredPermission) {
                    throw new AuthorizationException('الصلاحية المحددة في السياق لا تطابق العملية المطلوبة.');
                }

                if (! $this->permissions->hasPermission($context->actor, $requiredPermission)) {
                    throw new AuthorizationException("Missing required platform permission: {$requiredPermission}");
                }

                return $callback();
            }, 3);
        } catch (AuthorizationException $exception) {
            $this->audit->recordOutsideTransaction(
                $context->actor,
                $auditAction,
                $targetType,
                $targetId,
                'denied',
                $exception->getMessage(),
                businessId: (string) $targetBusiness->id,
            );
            throw $exception;
        } catch (Throwable $exception) {
            $this->audit->recordOutsideTransaction(
                $context->actor,
                $auditAction,
                $targetType,
                $targetId,
                'failed',
                $exception->getMessage(),
                businessId: (string) $targetBusiness->id,
            );
            throw $exception;
        }
    }

    /**
     * @param  array<string, mixed>  $input
     * @return array<string, mixed>
     */
    private function validateLocationInput(
        array $input,
        bool $creating,
        ?BusinessLocation $existing = null,
    ): array {
        $req = $creating ? 'required' : 'sometimes';
        $effectiveCountry = array_key_exists('country_code', $input) && is_string($input['country_code'])
            ? strtoupper(trim($input['country_code']))
            : ($existing?->country_code);

        if (array_key_exists('country_code', $input) && is_string($input['country_code'])) {
            $input['country_code'] = $effectiveCountry;
        }

        $shouldValidateGovernorate = $existing === null
            || GovernorateNormalizer::shouldValidateOnUpdate(
                $input,
                $existing->country_code,
                $existing->administrative_area,
            );

        if ($shouldValidateGovernorate && array_key_exists('administrative_area', $input)) {
            $input['administrative_area'] = GovernorateNormalizer::normalizeInput(
                $input['administrative_area'],
                $effectiveCountry,
            );
        }

        $validator = Validator::make($input, [
            'name' => [$req, 'string', 'min:2', 'max:160'],
            'type' => [$req, Rule::in(['branch', 'office', 'warehouse', 'store'])],
            'timezone' => [$req, 'string', 'timezone', 'max:64'],
            'country_code' => [$req, 'string', 'size:2', 'alpha'],
            'administrative_area' => [
                'nullable',
                'string',
                'max:160',
                GovernorateNormalizer::rule($effectiveCountry, $shouldValidateGovernorate),
            ],
            'locality' => ['nullable', 'string', 'max:160'],
            'district' => ['nullable', 'string', 'max:160'],
            'street_address' => ['nullable', 'string', 'max:300'],
            'address_notes' => ['nullable', 'string', 'max:2000'],
            'latitude' => ['nullable', 'numeric', 'between:-90,90'],
            'longitude' => ['nullable', 'numeric', 'between:-180,180'],
            'status' => ['sometimes', Rule::in(['active', 'temporarily_closed', 'closed'])],
        ]);

        if (
            $existing !== null
            && $shouldValidateGovernorate
            && ! array_key_exists('administrative_area', $input)
            && GovernorateNormalizer::isYemen($effectiveCountry)
            && is_string($existing->administrative_area)
            && trim($existing->administrative_area) !== ''
        ) {
            $normalizedExisting = GovernorateNormalizer::normalizeInput(
                $existing->administrative_area,
                $effectiveCountry,
            );
            $validator->after(function ($validator) use ($normalizedExisting): void {
                if (! in_array($normalizedExisting, GovernorateNormalizer::CANONICAL, true)) {
                    $validator->errors()->add(
                        'administrative_area',
                        GovernorateNormalizer::INVALID_MESSAGE,
                    );
                }
            });
        }

        return $validator->validate();
    }
}
