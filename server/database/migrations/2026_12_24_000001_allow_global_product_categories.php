<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        DB::statement('ALTER TABLE product_categories DROP CONSTRAINT IF EXISTS product_categories_sector_code_unique');
        DB::statement('DROP INDEX IF EXISTS product_categories_sector_code_unique');
        DB::statement('ALTER TABLE product_categories ALTER COLUMN business_category_id DROP NOT NULL');
        DB::statement('
            CREATE UNIQUE INDEX product_categories_sector_code_unique
            ON product_categories (business_category_id, code)
            NULLS NOT DISTINCT
        ');
    }

    public function down(): void
    {
        DB::statement('DROP INDEX IF EXISTS product_categories_sector_code_unique');
        DB::statement('ALTER TABLE product_categories ALTER COLUMN business_category_id SET NOT NULL');
        DB::statement('
            ALTER TABLE product_categories
            ADD CONSTRAINT product_categories_sector_code_unique
            UNIQUE (business_category_id, code)
        ');
    }
};
