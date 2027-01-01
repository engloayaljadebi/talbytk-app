<?php

declare(strict_types=1);

namespace Tests\Feature\Notification;

use App\Events\Order\SupplierOrderFulfillmentUpdated;
use App\Events\Order\SupplierOrderResponseSubmitted;
use App\Listeners\Order\SendOrderFulfillmentStatusChangedNotification;
use App\Listeners\Order\SendOrderResponseReceivedNotification;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Str;
use Tests\TestCase;

final class Wave4ANotificationListenerStatusTest extends TestCase
{
    use RefreshDatabase;

    public function test_response_notification_is_skipped_for_suspended_and_disabled_customers(): void
    {
        $listener = new SendOrderResponseReceivedNotification;

        foreach (['suspended', 'disabled'] as $status) {
            $customer = User::factory()->create(['status' => $status]);

            $listener->handle(new SupplierOrderResponseSubmitted(
                customerUserId: $customer->id,
                orderId: (string) Str::uuid(),
                orderRecipientId: (string) Str::uuid(),
                responseId: (string) Str::uuid(),
                supplierId: (string) Str::uuid(),
                supplierName: 'Test Supplier',
            ));

            $this->assertSame(0, $customer->notifications()->count());
        }
    }

    public function test_fulfillment_notification_is_skipped_for_suspended_and_disabled_customers(): void
    {
        $listener = new SendOrderFulfillmentStatusChangedNotification;

        foreach (['suspended', 'disabled'] as $status) {
            $customer = User::factory()->create(['status' => $status]);

            $listener->handle(new SupplierOrderFulfillmentUpdated(
                customerUserId: $customer->id,
                orderId: (string) Str::uuid(),
                orderRecipientId: (string) Str::uuid(),
                supplierId: (string) Str::uuid(),
                supplierName: 'Test Supplier',
                fulfillmentStatus: 'preparing',
                fulfillmentVersion: 2,
            ));

            $this->assertSame(0, $customer->notifications()->count());
        }
    }
}
