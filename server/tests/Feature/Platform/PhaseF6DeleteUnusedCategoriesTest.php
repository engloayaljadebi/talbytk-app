<?php

declare(strict_types=1);

namespace Tests\Feature\Platform;

use App\Filament\Resources\BusinessCategories\Pages\ManageBusinessCategories;
use App\Filament\Resources\ProductCategories\Pages\ManageProductCategories;
use App\Models\AuditLog;
use App\Models\Business;
use App\Models\BusinessCategory;
use App\Models\PlatformRoleAssignment;
use App\Models\Product;
use App\Models\ProductCategory;
use App\Models\User;
use App\Services\Business\BusinessCategoryManagementService;
use App\Services\Platform\ProductCategoryService;
use Database\Seeders\PlatformRbacSeeder;
use Filament\Facades\Filament;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Validation\ValidationException;
use Livewire\Livewire;
use Tests\TestCase;

final class PhaseF6DeleteUnusedCategoriesTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        $this->seed(PlatformRbacSeeder::class);
        Filament::setCurrentPanel(Filament::getPanel('admin'));
    }

    public function test_unused_business_category_can_be_deleted_and_used_one_is_blocked(): void
    {
        $admin = $this->makeRoleUser('platform_admin');
        $empty = BusinessCategory::query()->create(['code' => 'empty_sector', 'name_ar' => 'قطاع فارغ', 'is_active' => true]);
        $parent = BusinessCategory::query()->create(['code' => 'parent_sector', 'name_ar' => 'قطاع أب', 'is_active' => true]);
        $child = BusinessCategory::query()->create(['code' => 'child_sector', 'name_ar' => 'قطاع ابن', 'parent_id' => $parent->id, 'is_active' => true]);
        $used = BusinessCategory::query()->create(['code' => 'used_sector', 'name_ar' => 'قطاع مستخدم', 'is_active' => true]);

        $business = Business::query()->create(['name' => 'Store A', 'status' => 'active']);
        $business->categories()->attach($used->id, ['created_at' => now()]);

        $service = app(BusinessCategoryManagementService::class);

        // Blocked when it has children or assigned businesses.
        $this->assertThrows(fn () => $service->deleteUnused($admin, $parent), ValidationException::class);
        $this->assertThrows(fn () => $service->deleteUnused($admin, $used), ValidationException::class);

        // Delete empty category from Filament and verify audit log.
        $this->actingAs($admin);
        Livewire::test(ManageBusinessCategories::class)
            ->callTableAction('deleteUnused', record: $empty, data: ['reason' => 'Created by mistake'])
            ->assertNotified('تم حذف الفئة غير المستخدمة بنجاح');

        $this->assertDatabaseMissing('business_categories', ['id' => $empty->id]);
        $this->assertDatabaseHas(AuditLog::class, [
            'action' => 'business_category.deleted',
            'actor_user_id' => $admin->id,
            'target_id' => $empty->id,
            'outcome' => 'succeeded',
        ]);

        // After deleting child, parent becomes deletable.
        $service->deleteUnused($admin, $child);
        $service->deleteUnused($admin, $parent);
        $this->assertDatabaseMissing('business_categories', ['id' => $parent->id]);
    }

    public function test_unused_product_category_can_be_deleted_and_used_one_is_blocked(): void
    {
        $admin = $this->makeRoleUser('platform_admin');
        $sector = BusinessCategory::query()->create(['code' => 'phones_f6', 'name_ar' => 'الهواتف', 'is_active' => true]);
        $supplier = Business::query()->create(['name' => 'Mobile Store', 'status' => 'active']);
        $supplier->categories()->attach($sector->id, ['created_at' => now()]);

        $emptyCat = ProductCategory::query()->create([
            'business_category_id' => $sector->id,
            'code' => 'empty_pc',
            'name_ar' => 'تصنيف فارغ',
            'is_active' => true,
        ]);
        $usedCat = ProductCategory::query()->create([
            'business_category_id' => $sector->id,
            'code' => 'used_pc',
            'name_ar' => 'تصنيف مستخدم',
            'is_active' => true,
        ]);

        Product::query()->create([
            'supplier_id' => $supplier->id,
            'name' => 'Phone Z',
            'category' => 'هواتف',
            'product_category_id' => $usedCat->id,
            'price' => 100.00,
            'quantity' => 1,
            'is_available' => true,
        ]);

        $this->assertThrows(
            fn () => app(ProductCategoryService::class)->deleteUnused($admin, $usedCat),
            ValidationException::class,
        );

        $this->actingAs($admin);
        Livewire::test(ManageProductCategories::class)
            ->callTableAction('deleteUnused', record: $emptyCat)
            ->assertNotified('تم حذف التصنيف غير المستخدم بنجاح');

        $this->assertDatabaseMissing('product_categories', ['id' => $emptyCat->id]);
        $this->assertDatabaseHas(AuditLog::class, [
            'action' => 'product_category.deleted',
            'actor_user_id' => $admin->id,
            'target_id' => $emptyCat->id,
            'outcome' => 'succeeded',
        ]);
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
