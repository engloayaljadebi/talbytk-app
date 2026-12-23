<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('product_categories', function (Blueprint $table): void {
            $table->uuid('id')->primary()->default(DB::raw('gen_random_uuid()'));
            $table->uuid('business_category_id');
            $table->uuid('parent_id')->nullable();
            $table->string('code', 80);
            $table->string('name_ar', 150);
            $table->integer('sort_order')->default(0);
            $table->boolean('is_active')->default(true);
            $table->timestampsTz();

            $table->unique(
                ['business_category_id', 'code'],
                'product_categories_sector_code_unique',
            );
            $table->unique(
                ['id', 'business_category_id'],
                'product_categories_id_sector_unique',
            );
            $table->index(
                ['business_category_id', 'parent_id', 'is_active', 'sort_order'],
                'product_categories_tree_index',
            );

            $table->foreign('business_category_id', 'product_categories_sector_fk')
                ->references('id')
                ->on('business_categories')
                ->restrictOnDelete();
        });

        DB::statement("
            ALTER TABLE product_categories
            ADD CONSTRAINT product_categories_code_check
            CHECK (code ~ '^[a-z][a-z0-9_]*$')
        ");

        DB::statement('
            ALTER TABLE product_categories
            ADD CONSTRAINT product_categories_not_self_parent
            CHECK (parent_id IS NULL OR parent_id <> id)
        ');

        // Composite FK ensures a child product category stays inside the exact same business_category.
        DB::statement('
            ALTER TABLE product_categories
            ADD CONSTRAINT product_categories_parent_same_sector_fk
            FOREIGN KEY (parent_id, business_category_id)
            REFERENCES product_categories (id, business_category_id)
            ON DELETE RESTRICT
        ');

        Schema::table('products', function (Blueprint $table): void {
            $table->uuid('product_category_id')->nullable()->after('category');

            $table->foreign('product_category_id', 'products_product_category_fk')
                ->references('id')
                ->on('product_categories')
                ->restrictOnDelete();

            $table->index(
                ['supplier_id', 'product_category_id'],
                'products_supplier_product_category_index',
            );
        });

        Schema::create('product_attributes', function (Blueprint $table): void {
            $table->uuid('id')->primary()->default(DB::raw('gen_random_uuid()'));
            $table->uuid('business_category_id')->nullable();
            $table->uuid('product_category_id')->nullable();
            $table->string('code', 80);
            $table->string('name_ar', 150);
            $table->string('data_type', 20);
            $table->string('unit', 30)->nullable();
            $table->boolean('is_required')->default(false);
            $table->boolean('is_filterable')->default(false);
            $table->integer('sort_order')->default(0);
            $table->boolean('is_active')->default(true);
            $table->timestampsTz();

            $table->foreign('business_category_id', 'product_attributes_sector_fk')
                ->references('id')
                ->on('business_categories')
                ->restrictOnDelete();

            $table->index(
                ['business_category_id', 'product_category_id', 'is_active', 'sort_order'],
                'product_attributes_scope_index',
            );
        });

        DB::statement("
            ALTER TABLE product_attributes
            ADD CONSTRAINT product_attributes_code_check
            CHECK (code ~ '^[a-z][a-z0-9_]*$')
        ");

        DB::statement("
            ALTER TABLE product_attributes
            ADD CONSTRAINT product_attributes_data_type_check
            CHECK (data_type IN ('text', 'integer', 'decimal', 'boolean', 'select', 'multi_select'))
        ");

        DB::statement('
            ALTER TABLE product_attributes
            ADD CONSTRAINT product_attributes_scope_check
            CHECK (product_category_id IS NULL OR business_category_id IS NOT NULL)
        ');

        // Composite FK ensures product_category_id belongs to the declared business_category_id.
        DB::statement('
            ALTER TABLE product_attributes
            ADD CONSTRAINT product_attributes_product_category_same_sector_fk
            FOREIGN KEY (product_category_id, business_category_id)
            REFERENCES product_categories (id, business_category_id)
            ON DELETE RESTRICT
        ');

        // PostgreSQL 15+ (verified PG 17.2): prevents duplicate codes even when scope columns are NULL.
        DB::statement('
            CREATE UNIQUE INDEX product_attributes_scope_code_unique
            ON product_attributes (business_category_id, product_category_id, code)
            NULLS NOT DISTINCT
        ');

        Schema::create('product_attribute_options', function (Blueprint $table): void {
            $table->uuid('id')->primary()->default(DB::raw('gen_random_uuid()'));
            $table->uuid('attribute_id');
            $table->string('code', 80);
            $table->string('label_ar', 150);
            $table->integer('sort_order')->default(0);
            $table->boolean('is_active')->default(true);
            $table->timestampsTz();

            $table->unique(
                ['attribute_id', 'code'],
                'product_attribute_options_attr_code_unique',
            );
            $table->unique(
                ['id', 'attribute_id'],
                'product_attribute_options_id_attr_unique',
            );

            $table->foreign('attribute_id', 'product_attribute_options_attr_fk')
                ->references('id')
                ->on('product_attributes')
                ->restrictOnDelete();
        });

        DB::statement("
            ALTER TABLE product_attribute_options
            ADD CONSTRAINT product_attribute_options_code_check
            CHECK (code ~ '^[a-z][a-z0-9_]*$')
        ");

        Schema::create('product_attribute_values', function (Blueprint $table): void {
            $table->uuid('id')->primary()->default(DB::raw('gen_random_uuid()'));
            $table->uuid('product_id');
            $table->uuid('attribute_id');
            $table->text('value_text')->nullable();
            $table->decimal('value_number', 18, 4)->nullable();
            $table->boolean('value_boolean')->nullable();
            $table->uuid('option_id')->nullable();
            $table->jsonb('multi_option_ids')->nullable();
            $table->timestampsTz();

            $table->unique(
                ['product_id', 'attribute_id'],
                'product_attribute_values_product_attr_unique',
            );

            $table->foreign('product_id', 'product_attribute_values_product_fk')
                ->references('id')
                ->on('products')
                ->cascadeOnDelete();

            $table->foreign('attribute_id', 'product_attribute_values_attr_fk')
                ->references('id')
                ->on('product_attributes')
                ->restrictOnDelete();

            $table->index(
                ['attribute_id', 'value_number'],
                'product_attribute_values_attr_num_index',
            );
            $table->index(
                ['attribute_id', 'option_id'],
                'product_attribute_values_attr_opt_index',
            );
        });

        // Composite FK ensures option_id always belongs to the same attribute_id.
        DB::statement('
            ALTER TABLE product_attribute_values
            ADD CONSTRAINT product_attribute_values_option_same_attr_fk
            FOREIGN KEY (option_id, attribute_id)
            REFERENCES product_attribute_options (id, attribute_id)
            ON DELETE RESTRICT
        ');

        DB::statement('
            ALTER TABLE product_attribute_values
            ADD CONSTRAINT product_attribute_values_single_value_check
            CHECK (
                (CASE WHEN value_text IS NOT NULL THEN 1 ELSE 0 END)
                + (CASE WHEN value_number IS NOT NULL THEN 1 ELSE 0 END)
                + (CASE WHEN value_boolean IS NOT NULL THEN 1 ELSE 0 END)
                + (CASE WHEN option_id IS NOT NULL THEN 1 ELSE 0 END)
                + (CASE WHEN multi_option_ids IS NOT NULL THEN 1 ELSE 0 END)
                = 1
            )
        ');

        DB::statement("
            ALTER TABLE product_attribute_values
            ADD CONSTRAINT product_attribute_values_multi_option_array_check
            CHECK (multi_option_ids IS NULL OR jsonb_typeof(multi_option_ids) = 'array')
        ");

        DB::statement('
            CREATE INDEX product_attribute_values_multi_option_gin_index
            ON product_attribute_values USING GIN (multi_option_ids)
        ');
    }

    public function down(): void
    {
        Schema::dropIfExists('product_attribute_values');
        Schema::dropIfExists('product_attribute_options');
        Schema::dropIfExists('product_attributes');

        Schema::table('products', function (Blueprint $table): void {
            $table->dropIndex('products_supplier_product_category_index');
            $table->dropForeign('products_product_category_fk');
            $table->dropColumn('product_category_id');
        });

        Schema::dropIfExists('product_categories');
    }
};
