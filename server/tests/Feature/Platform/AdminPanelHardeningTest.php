<?php

declare(strict_types=1);

namespace Tests\Feature\Platform;

use App\Models\Business;
use App\Models\Product;
use App\Models\User;
use App\Services\Platform\AdminProductModerationService;
use Database\Seeders\PlatformRbacSeeder;
use Filament\Facades\Filament;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Database\Eloquent\ModelNotFoundException;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Crypt;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Symfony\Component\HttpKernel\Exception\ConflictHttpException;
use Tests\TestCase;

final class AdminPanelHardeningTest extends TestCase
{
    use RefreshDatabase;

    protected function setUp(): void
    {
        parent::setUp();

        $this->seed(PlatformRbacSeeder::class);
        Filament::setCurrentPanel(Filament::getPanel('admin'));
    }

    public function test_guest_accessing_private_assets_is_redirected_to_admin_login(): void
    {
        $user = User::factory()->create(['status' => 'active']);

        $this->get("/admin/private-assets/users/{$user->id}/profile-photo")
            ->assertRedirect('/admin/login');
    }

    public function test_regular_user_is_forbidden_from_new_resources_and_private_assets(): void
    {
        $user = User::factory()->create(['status' => 'active']);
        $target = User::factory()->create(['status' => 'active']);

        $this->actingAs($user, 'web')->get('/admin/businesses')->assertForbidden();
        $this->actingAs($user, 'web')->get('/admin/products')->assertForbidden();
        $this->actingAs($user, 'web')->get('/admin/orders')->assertForbidden();
        $this->actingAs($user, 'web')
            ->get("/admin/private-assets/users/{$target->id}/identity-front")
            ->assertForbidden();
    }

    public function test_revoked_admin_is_forbidden_from_new_resources_and_private_assets(): void
    {
        $admin = User::factory()->create(['status' => 'active']);
        $target = User::factory()->create(['status' => 'active']);
        $this->grantAdmin($admin);

        DB::table('platform_role_assignments')
            ->where('user_id', $admin->id)
            ->update(['revoked_at' => now()]);

        $this->actingAs($admin, 'web')->get('/admin/businesses')->assertForbidden();
        $this->actingAs($admin, 'web')->get('/admin/products')->assertForbidden();
        $this->actingAs($admin, 'web')->get('/admin/orders')->assertForbidden();
        $this->actingAs($admin, 'web')
            ->get("/admin/private-assets/users/{$target->id}/identity-front")
            ->assertForbidden();
    }

    public function test_platform_admin_can_access_all_new_resources(): void
    {
        $admin = User::factory()->create(['status' => 'active']);
        $this->grantAdmin($admin);

        $this->actingAs($admin, 'web')->get('/admin')->assertOk();
        $this->actingAs($admin, 'web')->get('/admin/businesses')->assertOk();
        $this->actingAs($admin, 'web')->get('/admin/products')->assertOk();
        $this->actingAs($admin, 'web')->get('/admin/orders')->assertOk();
    }

    public function test_authorized_admin_receives_private_decrypted_image_with_safe_headers(): void
    {
        Storage::fake('talbytk_private');

        $admin = User::factory()->create(['status' => 'active']);
        $target = User::factory()->create(['status' => 'active']);
        $this->grantAdmin($admin);

        $pngBytes = base64_decode(
            'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
            true,
        );

        Storage::disk('talbytk_private')->put(
            "users/{$target->id}/identity-front.enc",
            Crypt::encryptString((string) $pngBytes),
        );

        $response = $this->actingAs($admin, 'web')
            ->get("/admin/private-assets/users/{$target->id}/identity-front");

        $response->assertOk();
        $response->assertHeader('Content-Type', 'image/png');
        $response->assertHeader('X-Content-Type-Options', 'nosniff');
        $this->assertStringContainsString(
            'no-store',
            (string) $response->headers->get('Cache-Control'),
        );
    }

    public function test_private_asset_rejects_disallowed_mime_type(): void
    {
        Storage::fake('talbytk_private');

        $admin = User::factory()->create(['status' => 'active']);
        $target = User::factory()->create(['status' => 'active']);
        $this->grantAdmin($admin);

        Storage::disk('talbytk_private')->put(
            "users/{$target->id}/identity-front.enc",
            Crypt::encryptString('<svg xmlns="http://www.w3.org/2000/svg"></svg>'),
        );

        $this->actingAs($admin, 'web')
            ->get("/admin/private-assets/users/{$target->id}/identity-front")
            ->assertStatus(415);
    }

    public function test_product_moderation_service_enforces_version_and_authorization(): void
    {
        $admin = User::factory()->create(['status' => 'active']);
        $regular = User::factory()->create(['status' => 'active']);
        $this->grantAdmin($admin);

        $business = Business::query()->create([
            'name' => 'Test Supplier',
            'status' => 'active',
        ]);

        $product = Product::query()->create([
            'supplier_id' => $business->id,
            'name' => 'Moderation Test Product',
            'category' => 'General',
            'brand' => 'Brand',
            'price' => 10.00,
            'quantity' => 5,
            'is_available' => true,
        ]);

        $product->refresh();

        $service = app(AdminProductModerationService::class);

        $this->assertThrows(
            fn () => $service->setAvailability($regular, $product, false, (int) $product->version),
            AuthorizationException::class,
        );

        $this->assertThrows(
            fn () => $service->setAvailability($admin, $product, false, ((int) $product->version) + 99),
            ConflictHttpException::class,
        );

        $updated = $service->setAvailability($admin, $product, false, (int) $product->version);
        $this->assertFalse((bool) $updated->is_available);
        $this->assertSame(((int) $product->version) + 1, (int) $updated->version);

        $product->delete();

        $this->assertThrows(
            fn () => $service->setAvailability($admin, $product, true, (int) $updated->version),
            ModelNotFoundException::class,
        );
    }

    private function grantAdmin(User $user): void
    {
        DB::table('platform_role_assignments')->insert([
            'user_id' => $user->id,
            'role_code' => 'platform_super_admin',
            'granted_at' => now()->subMinute(),
        ]);
    }
}
