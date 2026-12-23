<?php

declare(strict_types=1);

namespace Tests\Feature\Platform;

use App\Filament\Resources\Products\Pages\ViewProduct;
use App\Filament\Resources\Products\RelationManagers\AttributeValuesRelationManager;
use App\Models\AuditLog;
use App\Models\Business;
use App\Models\BusinessCategory;
use App\Models\PlatformRoleAssignment;
use App\Models\Product;
use App\Models\ProductAttribute;
use App\Models\ProductAttributeOption;
use App\Models\ProductCategory;
use App\Models\User;
use Database\Seeders\PlatformRbacSeeder;
use Filament\Facades\Filament;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Livewire\Livewire;
use Tests\TestCase;

final class PhaseF2ProductFilamentTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        $this->seed(PlatformRbacSeeder::class);
        Filament::setCurrentPanel(Filament::getPanel('admin'));
    }

    public function test_supervisor_can_view_product_and_attributes_but_cannot_edit(): void
    {
        $supervisor = $this->makeRoleUser('platform_supervisor');
        [$product] = $this->makeProductInSector('phones_f2_sup');

        $this->actingAs($supervisor);

        Livewire::test(ViewProduct::class, ['record' => $product->getRouteKey()])
            ->assertOk()
            ->assertActionHidden('editProduct');

        Livewire::test(AttributeValuesRelationManager::class, [
            'ownerRecord' => $product,
            'pageClass' => ViewProduct::class,
        ])
            ->assertOk()
            ->assertTableActionHidden('setAttributeValue');
    }

    public function test_admin_can_update_product_assign_category_and_set_attribute_value(): void
    {
        $admin = $this->makeRoleUser('platform_admin');
        [$product, $sector, $category] = $this->makeProductInSector('phones_f2_admin');

        $attr = ProductAttribute::query()->create([
            'business_category_id' => $sector->id,
            'product_category_id' => $category->id,
            'code' => 'storage_cap',
            'name_ar' => 'السعة التخزينية',
            'data_type' => 'select',
            'is_active' => true,
        ]);
        $opt256 = ProductAttributeOption::query()->create([
            'attribute_id' => $attr->id,
            'code' => 'gb_256',
            'label_ar' => '256GB',
            'is_active' => true,
        ]);

        $this->actingAs($admin);

        $initialVersion = (int) $product->version;

        Livewire::test(ViewProduct::class, ['record' => $product->getRouteKey()])
            ->callAction('editProduct', [
                'name' => 'Updated Phone Pro',
                'product_category_id' => $category->id,
                'brand' => 'Acme',
                'price' => 450.00,
                'quantity' => 12,
                'is_available' => true,
                'description' => 'Updated by admin',
                'reason' => 'Catalog normalization',
            ])
            ->assertNotified('تم تحديث بيانات المنتج بنجاح');

        $product->refresh();
        $this->assertSame('Updated Phone Pro', $product->name);
        $this->assertSame($category->id, $product->product_category_id);
        $this->assertSame($initialVersion + 1, (int) $product->version);
        $this->assertDatabaseHas(AuditLog::class, [
            'action' => 'product.updated_by_admin',
            'actor_user_id' => $admin->id,
            'target_id' => $product->id,
            'outcome' => 'succeeded',
        ]);

        // Set dynamic select attribute value via ProductAttributeService.
        Livewire::test(AttributeValuesRelationManager::class, [
            'ownerRecord' => $product,
            'pageClass' => ViewProduct::class,
        ])
            ->callTableAction('setAttributeValue', data: [
                'attribute_id' => $attr->id,
                'option_id' => $opt256->id,
            ])
            ->assertNotified('تم حفظ قيمة الخاصية بنجاح');

        $this->assertDatabaseHas('product_attribute_values', [
            'product_id' => $product->id,
            'attribute_id' => $attr->id,
            'option_id' => $opt256->id,
        ]);
        $this->assertDatabaseHas(AuditLog::class, [
            'action' => 'product_attribute_value.set_by_admin',
            'actor_user_id' => $admin->id,
            'outcome' => 'succeeded',
        ]);
    }

    /** @return array{0: Product, 1: BusinessCategory, 2: ProductCategory} */
    private function makeProductInSector(string $code): array
    {
        $sector = BusinessCategory::query()->create(['code' => $code, 'name_ar' => 'هواتف', 'is_active' => true]);
        $category = ProductCategory::query()->create([
            'business_category_id' => $sector->id,
            'code' => 'smart_'.$code,
            'name_ar' => 'هواتف ذكية',
            'is_active' => true,
        ]);
        $supplier = Business::query()->create(['name' => 'Mobile Store '.$code, 'status' => 'active']);
        $supplier->categories()->attach($sector->id, ['created_at' => now()]);

        $product = Product::query()->create([
            'supplier_id' => $supplier->id,
            'name' => 'Legacy Phone',
            'category' => 'هواتف',
            'price' => 300.00,
            'quantity' => 5,
            'is_available' => true,
        ]);
        $product->refresh();

        return [$product, $sector, $category];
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
