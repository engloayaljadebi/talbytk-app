<?php

declare(strict_types=1);

namespace Tests\Feature\Platform;

use App\Enums\Order\FulfillmentStatus;
use App\Filament\Resources\Orders\Pages\ViewOrder;
use App\Filament\Resources\Orders\RelationManagers\RecipientsRelationManager;
use App\Models\Business;
use App\Models\Order;
use App\Models\OrderItem;
use App\Models\OrderRecipient;
use App\Models\OrderRecipientFulfillmentHistory;
use App\Models\PlatformRoleAssignment;
use App\Models\Product;
use App\Models\User;
use Database\Seeders\PlatformRbacSeeder;
use Filament\Facades\Filament;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Livewire\Livewire;
use Tests\TestCase;

final class PhaseF3OrderDetailsFilamentTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        $this->seed(PlatformRbacSeeder::class);
        Filament::setCurrentPanel(Filament::getPanel('admin'));
    }

    public function test_viewer_can_open_recipient_details_modal_with_fulfillment_history(): void
    {
        $supervisor = $this->makeRoleUser('platform_supervisor');
        $buyer = User::factory()->create(['status' => 'active']);
        $supplier = Business::query()->create(['name' => 'Test Supplier Co', 'status' => 'active']);

        $order = Order::query()->create([
            'user_id' => $buyer->id,
            'status' => 'confirmed',
            'version' => 1,
        ]);

        $product = Product::query()->create([
            'supplier_id' => $supplier->id,
            'name' => 'Sample Cable',
            'category' => 'cables',
            'price' => 10.00,
            'quantity' => 20,
            'is_available' => true,
        ]);

        OrderItem::query()->create([
            'order_id' => $order->id,
            'product_id' => $product->id,
            'supplier_id' => $supplier->id,
            'supplier_name' => $supplier->name,
            'product_name' => 'Sample Cable',
            'quantity' => 5,
            'unit_price' => 10.00,
        ]);

        $recipient = OrderRecipient::query()->create([
            'order_id' => $order->id,
            'supplier_id' => $supplier->id,
            'supplier_name' => 'Test Supplier Co',
            'fulfillment_status' => FulfillmentStatus::Preparing,
            'fulfillment_version' => 1,
        ]);

        OrderRecipientFulfillmentHistory::query()->create([
            'order_recipient_id' => $recipient->id,
            'actor_user_id' => $buyer->id,
            'from_status' => FulfillmentStatus::Confirmed,
            'to_status' => FulfillmentStatus::Preparing,
        ]);

        $this->actingAs($supervisor);

        Livewire::test(RecipientsRelationManager::class, [
            'ownerRecord' => $order,
            'pageClass' => ViewOrder::class,
        ])
            ->assertOk()
            ->assertCanSeeTableRecords([$recipient])
            ->assertTableActionVisible('viewRecipientDetails', $recipient);
    }

    private function makeRoleUser(string $roleCode): User
    {
        $user = User::factory()->create(['status' => 'active']);

        PlatformRoleAssignment::query()->create([
            'user_id' => $user->id,
            'role_code' => $roleCode,
            'granted_at' => now()->subMinute(),
        ]);

        return $user;
    }
}
