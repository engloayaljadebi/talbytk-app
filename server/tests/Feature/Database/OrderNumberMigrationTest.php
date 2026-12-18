<?php

namespace Tests\Feature\Database;

use App\Models\Business;
use App\Models\User;
use Illuminate\Database\QueryException;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Tests\Concerns\CleansOrdersBeforeRollback;
use Tests\TestCase;

class OrderNumberMigrationTest extends TestCase
{
    use CleansOrdersBeforeRollback;

    public function test_migration_000002_succeeds_on_empty_orders_table(): void
    {
        if (DB::connection()->getDriverName() !== 'pgsql') {
            $this->markTestSkipped('Order number migration requires PostgreSQL.');
        }

        $migration = require database_path(
            'migrations/2026_12_14_000002_enforce_order_number_integrity.php',
        );

        $migration->down();
        DB::table('orders')->delete();

        $migration->up();

        $isNullable = DB::selectOne(<<<'SQL'
            SELECT is_nullable
            FROM information_schema.columns
            WHERE table_schema = 'public'
              AND table_name = 'orders'
              AND column_name = 'order_number'
            SQL);

        $this->assertNotNull($isNullable);
        $this->assertSame('NO', $isNullable->is_nullable);

        $buyer = User::factory()->create();
        $supplier = Business::query()->create([
            'name' => 'Legacy Test Supplier',
            'status' => 'active',
        ]);
        $newOrderId = (string) Str::uuid7();

        DB::table('orders')->insert([
            'id' => $newOrderId,
            'user_id' => $buyer->id,
            'status' => 'pending',
            'created_at' => now(),
            'updated_at' => now(),
        ]);

        $assigned = DB::table('orders')->where('id', $newOrderId)->value('order_number');
        $this->assertMatchesRegularExpression('/^TK-[0-9]{12}$/', $assigned);
        $this->assertNotSame('TK-000000000000', $assigned);
    }

    public function test_migration_000002_backfills_legacy_orders_preserves_existing_and_syncs_sequence(): void
    {
        if (DB::connection()->getDriverName() !== 'pgsql') {
            $this->markTestSkipped('Order number migration requires PostgreSQL.');
        }

        $migration = require database_path(
            'migrations/2026_12_14_000002_enforce_order_number_integrity.php',
        );

        $migration->down();
        DB::table('orders')->delete();

        $buyer = User::factory()->create();
        $supplier = Business::query()->create([
            'name' => 'Legacy Test Supplier',
            'status' => 'active',
        ]);

        $existingOrderId = (string) Str::uuid7();
        $legacyOlderId = (string) Str::uuid7();
        $legacyNewerId = (string) Str::uuid7();
        $legacyItemId = (string) Str::uuid7();

        $t1 = Carbon::parse('2026-08-20 10:00:00+00:00');
        $t2 = Carbon::parse('2026-08-21 10:00:00+00:00');
        $t3 = Carbon::parse('2026-08-22 10:00:00+00:00');

        // Existing numbered order with a higher number than current sequence
        DB::table('orders')->insert([
            'id' => $existingOrderId,
            'user_id' => $buyer->id,
            'order_number' => 'TK-000000000050',
            'status' => 'pending',
            'created_at' => $t1,
            'updated_at' => $t1,
        ]);

        // Legacy unnumbered orders
        DB::table('orders')->insert([
            'id' => $legacyNewerId,
            'user_id' => $buyer->id,
            'order_number' => null,
            'status' => 'pending',
            'created_at' => $t3,
            'updated_at' => $t3,
        ]);

        DB::table('orders')->insert([
            'id' => $legacyOlderId,
            'user_id' => $buyer->id,
            'order_number' => null,
            'status' => 'pending',
            'created_at' => $t2,
            'updated_at' => $t2,
        ]);

        DB::table('order_items')->insert([
            'id' => $legacyItemId,
            'order_id' => $legacyOlderId,
            'product_id' => 'prod-1',
            'product_name' => 'Legacy Product',
            'unit_price' => '10.00',
            'quantity' => 2,
            'supplier_id' => $supplier->id,
            'supplier_name' => $supplier->name,
            'created_at' => $t2,
            'updated_at' => $t2,
        ]);

        $migration->up();

        // Existing order number is preserved
        $this->assertSame(
            'TK-000000000050',
            DB::table('orders')->where('id', $existingOrderId)->value('order_number')
        );

        // Legacy orders are backfilled in (created_at, id) order after max existing
        $olderNumber = DB::table('orders')->where('id', $legacyOlderId)->value('order_number');
        $newerNumber = DB::table('orders')->where('id', $legacyNewerId)->value('order_number');

        $this->assertSame('TK-000000000051', $olderNumber);
        $this->assertSame('TK-000000000052', $newerNumber);

        // UUID & relations preserved
        $this->assertSame(
            $legacyOlderId,
            DB::table('order_items')->where('id', $legacyItemId)->value('order_id')
        );

        // New order gets next sequence value without duplicates
        $freshOrderId = (string) Str::uuid7();
        DB::table('orders')->insert([
            'id' => $freshOrderId,
            'user_id' => $buyer->id,
            'status' => 'pending',
            'created_at' => now(),
            'updated_at' => now(),
        ]);

        $this->assertSame(
            'TK-000000000053',
            DB::table('orders')->where('id', $freshOrderId)->value('order_number')
        );

        // Immutability trigger blocks updates to order_number
        $this->expectException(QueryException::class);
        DB::table('orders')
            ->where('id', $legacyOlderId)
            ->update(['order_number' => 'TK-000000000999']);
    }

    public function test_migration_000002_is_idempotent_when_rerun(): void
    {
        if (DB::connection()->getDriverName() !== 'pgsql') {
            $this->markTestSkipped('Order number migration requires PostgreSQL.');
        }

        $migration = require database_path(
            'migrations/2026_12_14_000002_enforce_order_number_integrity.php',
        );

        $buyer = User::factory()->create();
        $supplier = Business::query()->create([
            'name' => 'Legacy Test Supplier',
            'status' => 'active',
        ]);
        $orderId = (string) Str::uuid7();

        DB::table('orders')->insert([
            'id' => $orderId,
            'user_id' => $buyer->id,
            'status' => 'pending',
            'created_at' => now(),
            'updated_at' => now(),
        ]);

        $before = DB::table('orders')->where('id', $orderId)->value('order_number');

        // Re-run up() when already enforced
        $migration->up();

        $after = DB::table('orders')->where('id', $orderId)->value('order_number');
        $this->assertSame($before, $after);
    }

    public function test_new_orders_generate_unique_sequential_order_numbers(): void
    {
        if (DB::connection()->getDriverName() !== 'pgsql') {
            $this->markTestSkipped('Order number migration requires PostgreSQL.');
        }

        $buyer = User::factory()->create();
        $supplier = Business::query()->create([
            'name' => 'Legacy Test Supplier',
            'status' => 'active',
        ]);
        $numbers = [];

        for ($i = 0; $i < 5; $i++) {
            $id = (string) Str::uuid7();
            DB::table('orders')->insert([
                'id' => $id,
                'user_id' => $buyer->id,
                'status' => 'pending',
                'created_at' => now(),
                'updated_at' => now(),
            ]);
            $numbers[] = DB::table('orders')->where('id', $id)->value('order_number');
        }

        $this->assertCount(5, array_unique($numbers));
        $sorted = $numbers;
        sort($sorted);
        $this->assertSame($sorted, $numbers);
    }
}
