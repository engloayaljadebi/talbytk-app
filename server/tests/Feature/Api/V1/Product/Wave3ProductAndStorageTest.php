<?php

declare(strict_types=1);

namespace Tests\Feature\Api\V1\Product;

use App\Models\Business;
use App\Models\BusinessCapability;
use App\Models\BusinessCategory;
use App\Models\BusinessMembership;
use App\Models\Order;
use App\Models\OrderItem;
use App\Models\PlatformSetting;
use App\Models\Product;
use App\Models\ProductAttribute;
use App\Models\User;
use App\Services\Product\ProductDiscoveryService;
use App\Services\Product\ProductMutationService;
use App\Services\Product\ProductPublishingService;
use App\Services\User\PrivateUserAssetStorage;
use Database\Seeders\BusinessRoleSeeder;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;
use ReflectionMethod;
use Tests\TestCase;

final class Wave3ProductAndStorageTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        $this->seed(BusinessRoleSeeder::class);
    }

    public function test_update_without_category_key_succeeds_and_is_idempotent(): void
    {
        [$owner, $business] = $this->createSupplierBusiness();

        $product = Product::query()->create([
            'supplier_id' => $business->id,
            'name' => 'Old Name',
            'description' => 'Desc',
            'category' => 'General',
            'brand' => 'Brand',
            'price' => 10.00,
            'quantity' => 5,
            'is_available' => true,
            'version' => 1,
        ]);

        $service = app(ProductMutationService::class);
        $payload = [
            'name' => 'New Name',
            'description' => 'Desc',
            'brand' => 'Brand',
            'price' => 10.00,
            'quantity' => 5,
            'is_available' => true,
            'expected_version' => 1,
        ];

        $updated = $service->update($owner, $business->id, $product->id, $payload);
        $this->assertSame('New Name', $updated->name);
        $this->assertSame('General', $updated->category);
        $this->assertSame(2, (int) $updated->version);

        // Retry with stale expected_version=1 must succeed idempotently without Undefined array key "category".
        $retried = $service->update($owner, $business->id, $product->id, $payload);
        $this->assertSame('New Name', $retried->name);
        $this->assertSame(2, (int) $retried->version);
    }

    public function test_discovery_rejects_invalid_uuid_and_non_scalar_attribute_filters_without_500(): void
    {
        [$owner, $business, $category] = $this->createSupplierBusiness();

        $selectAttr = ProductAttribute::query()->create([
            'business_category_id' => $category->id,
            'code' => 'color_'.uniqid(),
            'name_ar' => 'اللون',
            'data_type' => 'select',
            'is_active' => true,
            'is_filterable' => true,
            'sort_order' => 1,
        ]);

        $service = app(ProductDiscoveryService::class);

        $invalidUuidResult = $service->getDiscoverableProducts($owner, 20, [
            'attributes' => [
                $selectAttr->id => 'not-a-uuid',
            ],
        ]);
        $this->assertSame(0, $invalidUuidResult->total());

        $nonScalarResult = $service->getDiscoverableProducts($owner, 20, [
            'attributes' => [
                $selectAttr->id => ['nested' => 'array'],
            ],
        ]);
        $this->assertSame(0, $nonScalarResult->total());
    }

    public function test_payload_hash_is_stable_regardless_of_attribute_or_key_order(): void
    {
        $service = app(ProductPublishingService::class);
        $method = new ReflectionMethod($service, 'payloadHash');
        $method->setAccessible(true);

        $base = [
            'name' => 'Rice',
            'description' => 'Long grain',
            'category' => 'Food',
            'brand' => 'Acme',
            'price' => '12.50',
            'quantity' => 10,
            'is_available' => true,
        ];

        $hashA = $method->invoke($service, [
            ...$base,
            'attributes' => [
                ['attribute_id' => 'b-id', 'value_text' => 'red'],
                ['attribute_id' => 'a-id', 'multi_option_ids' => ['2', '1']],
            ],
        ], 'img-sha');

        $hashB = $method->invoke($service, [
            ...$base,
            'attributes' => [
                ['multi_option_ids' => ['1', '2'], 'attribute_id' => 'a-id'],
                ['value_text' => 'red', 'attribute_id' => 'b-id'],
            ],
        ], 'img-sha');

        $this->assertSame($hashA, $hashB);
    }

    public function test_private_storage_handles_decrypt_exception_and_replaces_old_extension(): void
    {
        Storage::fake('talbytk_private');
        $disk = Storage::disk('talbytk_private');
        $user = User::factory()->create(['status' => 'active']);
        $business = Business::query()->create(['name' => 'Store', 'status' => 'active']);

        $disk->put("users/{$user->id}/identity-document.enc", 'corrupted-ciphertext');
        $disk->put("users/{$user->id}/identity-front.enc", 'corrupted-ciphertext');
        $disk->put("users/{$user->id}/profile-photo.jpg", 'old-jpg');

        $storage = new PrivateUserAssetStorage;

        $this->assertNull($storage->readIdentityDocument($user));
        $this->assertNull($storage->readIdentityDocumentImage($user, 'front'));

        $png = UploadedFile::fake()->image('avatar.png', 10, 10);
        $stagingPath = 'staging/admin-user-creation/avatar.png';
        $disk->put($stagingPath, file_get_contents($png->getRealPath()));

        $storage->store($user, $business, [
            'profile_photo' => $stagingPath,
        ]);

        $this->assertFalse($disk->exists("users/{$user->id}/profile-photo.jpg"));
        $this->assertTrue($disk->exists("users/{$user->id}/profile-photo.png"));
    }

    public function test_publish_without_category_respects_require_product_category_setting(): void
    {
        [$owner, $business] = $this->createSupplierBusiness();
        $service = app(ProductPublishingService::class);

        $setting = PlatformSetting::query()->firstOrNew([
            'key' => 'catalog.products.require_product_category',
        ]);
        $setting->fill([
            'value_json' => false,
            'value_type' => 'boolean',
            'is_overridable_by_category' => true,
            'is_overridable_by_business' => true,
        ]);
        $setting->save();

        $payload = [
            'name' => 'Uncategorized Item',
            'price' => '15.00',
            'quantity' => 3,
            'is_available' => true,
        ];

        $published = $service->publish($owner, $business->id, $payload, (string) Str::uuid());
        $this->assertNull($published->product_category_id);

        $setting->update(['value_json' => true]);

        $this->expectException(ValidationException::class);
        $service->publish($owner, $business->id, $payload, (string) Str::uuid());
    }

    public function test_update_distinguishes_omitted_category_from_explicit_null_when_required(): void
    {
        [$owner, $business] = $this->createSupplierBusiness();

        PlatformSetting::query()->updateOrCreate(
            ['key' => 'catalog.products.require_product_category'],
            [
                'value_json' => true,
                'value_type' => 'boolean',
                'is_overridable_by_category' => true,
                'is_overridable_by_business' => true,
            ],
        );

        $product = Product::query()->create([
            'supplier_id' => $business->id,
            'name' => 'Legacy Product',
            'category' => 'General',
            'price' => 10.00,
            'quantity' => 5,
            'is_available' => true,
            'product_category_id' => null,
            'version' => 1,
        ]);

        $service = app(ProductMutationService::class);

        // Omitting product_category_id remains allowed for legacy partial updates.
        $updated = $service->update($owner, $business->id, $product->id, [
            'name' => 'Legacy Updated',
            'price' => 10.00,
            'quantity' => 5,
            'is_available' => true,
            'expected_version' => 1,
        ]);
        $this->assertSame('Legacy Updated', $updated->name);

        // Explicitly passing null is rejected when category is required.
        $this->expectException(ValidationException::class);
        $service->update($owner, $business->id, $product->id, [
            'name' => 'Legacy Null Cat',
            'product_category_id' => null,
            'price' => 10.00,
            'quantity' => 5,
            'is_available' => true,
            'expected_version' => 2,
        ]);
    }

    public function test_partial_storage_failure_preserves_existing_photo_and_cleans_staging(): void
    {
        Storage::fake('talbytk_private');
        $disk = Storage::disk('talbytk_private');
        $user = User::factory()->create(['status' => 'active']);
        $business = Business::query()->create(['name' => 'Store', 'status' => 'active']);

        $existingPhoto = "users/{$user->id}/profile-photo.jpg";
        $disk->put($existingPhoto, 'existing-valid-jpg');

        $png = UploadedFile::fake()->image('new.png', 10, 10);
        $photoStaging = 'staging/admin-user-creation/new.png';
        $badDocStaging = 'staging/admin-user-creation/not-an-image.txt';
        $disk->put($photoStaging, file_get_contents($png->getRealPath()));
        $disk->put($badDocStaging, 'plain text not image');

        $storage = new PrivateUserAssetStorage;

        try {
            $storage->store($user, $business, [
                'profile_photo' => $photoStaging,
                'identity_document_front' => $badDocStaging,
            ]);
            $this->fail('Expected ValidationException for unsupported MIME type.');
        } catch (ValidationException) {
            // Existing valid photo MUST survive partial failure.
            $this->assertTrue($disk->exists($existingPhoto));
            // Newly moved photo MUST be rolled back.
            $this->assertFalse($disk->exists("users/{$user->id}/profile-photo.png"));
            // Staging files MUST be cleaned (retry requires re-upload).
            $this->assertFalse($disk->exists($photoStaging));
            $this->assertFalse($disk->exists($badDocStaging));
        }
    }

    public function test_delete_unreferenced_image_safely_preserves_referenced_product_and_order_item_files(): void
    {
        Storage::fake('public');
        $disk = Storage::disk('public');
        [$owner, $business] = $this->createSupplierBusiness();

        $service = app(ProductMutationService::class);
        $method = new ReflectionMethod($service, 'deleteUnreferencedImageSafely');
        $method->setAccessible(true);

        $orderImagePath = "products/{$business->id}/products/shared-order.png";
        $softDeletedProductPath = "products/{$business->id}/products/shared-deleted.png";
        $orphanPath = "products/{$business->id}/products/orphan.png";

        $disk->put($orderImagePath, 'img-1');
        $disk->put($softDeletedProductPath, 'img-2');
        $disk->put($orphanPath, 'img-3');

        $snapshotProduct = Product::query()->create([
            'supplier_id' => $business->id,
            'name' => 'Snapshot Item',
            'price' => 10.00,
            'quantity' => 5,
            'is_available' => true,
            'image_url' => null,
        ]);

        $order = Order::query()->create([
            'user_id' => $owner->id,
            'status' => 'pending',
            'order_number' => 'ORD-W3-'.uniqid(),
        ]);
        OrderItem::query()->create([
            'order_id' => $order->id,
            'product_id' => $snapshotProduct->id,
            'supplier_id' => $business->id,
            'supplier_name' => $business->name,
            'product_name' => 'Snapshot Item',
            'unit_price' => 10.00,
            'quantity' => 1,
            'image_url' => $orderImagePath,
        ]);

        $softDeletedProduct = Product::query()->create([
            'supplier_id' => $business->id,
            'name' => 'Deleted Product',
            'price' => 10.00,
            'quantity' => 0,
            'is_available' => false,
            'image_url' => $softDeletedProductPath,
        ]);
        $softDeletedProduct->delete();

        $method->invoke($service, $disk, $orderImagePath);
        $method->invoke($service, $disk, $softDeletedProductPath);
        $method->invoke($service, $disk, $orphanPath);

        $this->assertTrue($disk->exists($orderImagePath));
        $this->assertTrue($disk->exists($softDeletedProductPath));
        $this->assertFalse($disk->exists($orphanPath));
    }

    /** @return array{0: User, 1: Business, 2: BusinessCategory} */
    private function createSupplierBusiness(): array
    {
        $owner = User::factory()->create(['status' => 'active']);
        $category = BusinessCategory::query()->create([
            'code' => 'trade_'.uniqid(),
            'name_ar' => 'تجارة',
            'is_active' => true,
        ]);

        $business = Business::query()->create([
            'name' => 'Supplier Store',
            'status' => 'active',
        ]);
        $business->categories()->attach($category->id);

        BusinessCapability::query()->firstOrCreate(
            ['code' => 'supplier'],
            ['name_ar' => 'مورد'],
        );
        $business->capabilities()->attach('supplier', ['enabled_at' => now()]);

        $membership = BusinessMembership::query()->create([
            'business_id' => $business->id,
            'user_id' => $owner->id,
            'status' => 'active',
            'joined_at' => now(),
        ]);
        $membership->roles()->attach('owner', ['assigned_at' => now()]);

        return [$owner, $business, $category];
    }
}
