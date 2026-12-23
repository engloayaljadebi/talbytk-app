<?php

declare(strict_types=1);

namespace App\Services\Business;

use App\Models\Business;
use App\Models\BusinessCapability;
use App\Models\User;
use App\Models\Verification;
use App\Models\VerificationEvent;
use App\Services\Platform\AdminAuditLogService;
use App\Services\Platform\PlatformPermissionResolver;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;
use Symfony\Component\HttpKernel\Exception\ConflictHttpException;
use Throwable;

final class SupplierApprovalReviewService
{
    public function __construct(
        private readonly PlatformPermissionResolver $permissions,
        private readonly AdminAuditLogService $audit,
    ) {}

    /**
     * Approve a pending application and activate its commercial capability.
     */
    public function approve(
        string $verificationId,
        User $reviewer,
        string $reviewNote,
    ): Verification {
        return $this->decide(
            $verificationId,
            $reviewer,
            'approved',
            $reviewNote,
            ['pending'],
            'verification.approved',
        );
    }

    /**
     * Reject a pending or requires_info application without enabling capability.
     */
    public function reject(
        string $verificationId,
        User $reviewer,
        string $reviewNote,
    ): Verification {
        return $this->decide(
            $verificationId,
            $reviewer,
            'rejected',
            $reviewNote,
            ['pending', 'requires_info'],
            'verification.rejected',
        );
    }

    /**
     * Request additional information on a pending application.
     */
    public function requestInfo(
        string $verificationId,
        User $reviewer,
        string $reviewNote,
    ): Verification {
        return $this->decide(
            $verificationId,
            $reviewer,
            'requires_info',
            $reviewNote,
            ['pending'],
            'verification.info_requested',
        );
    }

    /**
     * Revoke an approved verification and disable its commercial capability.
     */
    public function revoke(
        string $verificationId,
        User $reviewer,
        string $reason,
    ): Verification {
        return $this->decide(
            $verificationId,
            $reviewer,
            'revoked',
            $reason,
            ['approved'],
            'verification.revoked',
            isRevoke: true,
        );
    }

    /**
     * Return a requires_info application back to pending while preserving
     * prior review history inside verification_events.
     */
    public function resubmit(
        string $verificationId,
        User $actor,
        ?string $note = null,
    ): Verification {
        $trimmedNote = $note !== null && trim($note) !== '' ? trim($note) : null;

        try {
            return DB::transaction(function () use ($verificationId, $actor, $trimmedNote): Verification {
                if (! $this->permissions->isActiveUser($actor)) {
                    throw new AuthorizationException('An active user is required.');
                }

                $verification = Verification::query()
                    ->whereKey($verificationId)
                    ->whereIn('verification_type_code', ['supplier_approval', 'shop_approval'])
                    ->lockForUpdate()
                    ->firstOrFail();

                if ($verification->status !== 'requires_info') {
                    throw new ConflictHttpException('Only applications awaiting additional information can be resubmitted.');
                }

                $business = Business::query()
                    ->whereKey($verification->business_id)
                    ->lockForUpdate()
                    ->firstOrFail();

                $requiredPermission = $this->reviewPermissionFor($verification->verification_type_code);
                $isBusinessManager = $business->memberships()
                    ->where('user_id', $actor->id)
                    ->where('status', 'active')
                    ->whereHas('roles', fn ($q) => $q
                        ->whereIn('business_roles.code', ['owner', 'manager'])
                        ->where('business_roles.is_active', true))
                    ->exists();

                $isPlatformReviewer = $this->permissions->hasPermission($actor, $requiredPermission);

                if (! $isBusinessManager && ! $isPlatformReviewer) {
                    throw new AuthorizationException('You are not authorized to resubmit this verification.');
                }

                $fromStatus = $verification->status;

                $verification->update([
                    'status' => 'pending',
                    'requested_at' => now(),
                    'reviewed_by_user_id' => null,
                    'reviewed_at' => null,
                    'revoked_at' => null,
                    'review_note' => null,
                ]);

                $event = VerificationEvent::query()->create([
                    'verification_id' => $verification->id,
                    'actor_user_id' => $actor->id,
                    'from_status' => $fromStatus,
                    'to_status' => 'pending',
                    'note' => $trimmedNote,
                    'created_at' => now(),
                ]);

                $this->audit->record(
                    actor: $actor,
                    action: 'verification.resubmitted',
                    targetType: Verification::class,
                    targetId: (string) $verification->id,
                    outcome: 'succeeded',
                    reason: $trimmedNote,
                    changes: [
                        'before' => ['status' => $fromStatus],
                        'after' => ['status' => 'pending', 'verification_event_id' => (string) $event->id],
                    ],
                    allowedKeys: ['status', 'verification_event_id'],
                    businessId: (string) $business->id,
                    actorType: $isPlatformReviewer && ! $isBusinessManager ? 'platform_admin' : 'user',
                );

                return $verification->refresh();
            }, 3);
        } catch (AuthorizationException $exception) {
            $this->audit->recordOutsideTransaction($actor, 'verification.resubmitted', Verification::class, $verificationId, 'denied', $exception->getMessage());
            throw $exception;
        } catch (Throwable $exception) {
            $this->audit->recordOutsideTransaction($actor, 'verification.resubmitted', Verification::class, $verificationId, 'failed', $exception->getMessage());
            throw $exception;
        }
    }

    /**
     * @param  list<string>  $allowedFromStatuses
     */
    private function decide(
        string $verificationId,
        User $reviewer,
        string $decision,
        string $reviewNote,
        array $allowedFromStatuses,
        string $auditAction,
        bool $isRevoke = false,
    ): Verification {
        $note = trim($reviewNote);

        if (in_array($decision, ['rejected', 'requires_info', 'revoked'], true) && $note === '') {
            throw ValidationException::withMessages([
                'review_note' => match ($decision) {
                    'rejected' => 'A rejection reason is required.',
                    'requires_info' => 'A note explaining the required information is mandatory.',
                    'revoked' => 'A revocation reason is required.',
                    default => 'A review note is required.',
                },
            ]);
        }

        try {
            return DB::transaction(function () use (
                $verificationId,
                $reviewer,
                $decision,
                $note,
                $allowedFromStatuses,
                $auditAction,
                $isRevoke,
            ): Verification {
                if (! $this->permissions->isActiveUser($reviewer)) {
                    throw new AuthorizationException('An active platform reviewer is required.');
                }

                // Locks the verification so concurrent reviewers cannot race.
                $verification = Verification::query()
                    ->whereKey($verificationId)
                    ->whereIn('verification_type_code', ['supplier_approval', 'shop_approval'])
                    ->lockForUpdate()
                    ->firstOrFail();

                $requiredPermission = $isRevoke
                    ? $this->revokePermissionFor($verification->verification_type_code)
                    : $this->reviewPermissionFor($verification->verification_type_code);

                if (! $this->permissions->hasPermission($reviewer, $requiredPermission)) {
                    throw new AuthorizationException("Missing required platform permission: {$requiredPermission}");
                }

                if (! in_array($verification->status, $allowedFromStatuses, true)) {
                    throw new ConflictHttpException('This application cannot transition from its current status.');
                }

                if ($verification->requested_by_user_id === $reviewer->id) {
                    throw new AuthorizationException('Self-approval is not permitted.');
                }

                $business = Business::query()
                    ->whereKey($verification->business_id)
                    ->lockForUpdate()
                    ->firstOrFail();

                // Reviewers cannot review or revoke businesses in which they hold an active membership.
                $hasConflictOfInterest = $business->memberships()
                    ->where('user_id', $reviewer->id)
                    ->where('status', 'active')
                    ->exists();

                if ($hasConflictOfInterest) {
                    throw new AuthorizationException('A reviewer cannot review a business they belong to.');
                }

                if (! $isRevoke && $business->status !== 'active') {
                    throw new ConflictHttpException('The business must be active for review.');
                }

                $capabilityCode = $this->capabilityFor($verification->verification_type_code);

                if ($decision === 'approved') {
                    $this->activateCapability($business, $capabilityCode);
                } elseif ($decision === 'revoked') {
                    $this->disableCapability($business, $capabilityCode);
                }

                $fromStatus = $verification->status;
                $now = now();

                $verification->update([
                    'status' => $decision,
                    'reviewed_by_user_id' => $reviewer->id,
                    'reviewed_at' => $now,
                    'revoked_at' => $decision === 'revoked' ? $now : null,
                    'review_note' => $note !== '' ? $note : null,
                ]);

                $event = VerificationEvent::query()->create([
                    'verification_id' => $verification->id,
                    'actor_user_id' => $reviewer->id,
                    'from_status' => $fromStatus,
                    'to_status' => $decision,
                    'note' => $note !== '' ? $note : null,
                    'created_at' => $now,
                ]);

                $this->audit->record(
                    actor: $reviewer,
                    action: $auditAction,
                    targetType: Verification::class,
                    targetId: (string) $verification->id,
                    outcome: 'succeeded',
                    reason: $note !== '' ? $note : null,
                    changes: [
                        'before' => ['status' => $fromStatus],
                        'after' => [
                            'status' => $decision,
                            'verification_type_code' => $verification->verification_type_code,
                            'verification_event_id' => (string) $event->id,
                        ],
                    ],
                    allowedKeys: ['status', 'verification_type_code', 'verification_event_id'],
                    businessId: (string) $business->id,
                );

                return $verification->refresh();
            }, 3);
        } catch (AuthorizationException $exception) {
            $this->audit->recordOutsideTransaction($reviewer, $auditAction, Verification::class, $verificationId, 'denied', $exception->getMessage());
            throw $exception;
        } catch (Throwable $exception) {
            $this->audit->recordOutsideTransaction($reviewer, $auditAction, Verification::class, $verificationId, 'failed', $exception->getMessage());
            throw $exception;
        }
    }

    /**
     * Activate or re-enable the commercial capability without duplicating rows.
     */
    private function activateCapability(Business $business, string $capabilityCode): void
    {
        $isAvailable = BusinessCapability::query()
            ->where('code', $capabilityCode)
            ->whereNull('retired_at')
            ->exists();

        if (! $isAvailable) {
            throw new ConflictHttpException('Business capability is unavailable.');
        }

        $existing = DB::table('business_capability_assignments')
            ->where('business_id', $business->id)
            ->where('capability_code', $capabilityCode)
            ->lockForUpdate()
            ->first();

        if ($existing !== null) {
            if ($existing->disabled_at === null) {
                throw new ConflictHttpException('Business capability is already assigned.');
            }

            DB::table('business_capability_assignments')
                ->where('business_id', $business->id)
                ->where('capability_code', $capabilityCode)
                ->update([
                    'enabled_by_membership_id' => null,
                    'enabled_at' => now(),
                    'disabled_at' => null,
                ]);

            return;
        }

        $business->capabilities()->attach($capabilityCode, [
            'enabled_by_membership_id' => null,
            'enabled_at' => now(),
            'disabled_at' => null,
        ]);
    }

    private function disableCapability(Business $business, string $capabilityCode): void
    {
        DB::table('business_capability_assignments')
            ->where('business_id', $business->id)
            ->where('capability_code', $capabilityCode)
            ->whereNull('disabled_at')
            ->update([
                'disabled_at' => now(),
            ]);
    }

    private function capabilityFor(string $verificationTypeCode): string
    {
        return match ($verificationTypeCode) {
            'supplier_approval' => 'supplier',
            'shop_approval' => 'shop',
            default => throw new ConflictHttpException('Unsupported business approval type.'),
        };
    }

    private function reviewPermissionFor(string $verificationTypeCode): string
    {
        return match ($verificationTypeCode) {
            'supplier_approval' => 'review_supplier_approvals',
            'shop_approval' => 'review_shop_approvals',
            default => throw new ConflictHttpException('Unsupported business approval type.'),
        };
    }

    private function revokePermissionFor(string $verificationTypeCode): string
    {
        return match ($verificationTypeCode) {
            'supplier_approval' => 'revoke_supplier_approvals',
            'shop_approval' => 'revoke_shop_approvals',
            default => throw new ConflictHttpException('Unsupported business approval type.'),
        };
    }
}
