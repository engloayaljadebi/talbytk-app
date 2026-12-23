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
        Schema::create('platform_settings', function (Blueprint $table): void {
            $table->uuid('id')->primary()->default(DB::raw('gen_random_uuid()'));
            $table->string('key', 120)->unique('platform_settings_key_unique');
            $table->jsonb('value_json');
            $table->string('value_type', 20);
            $table->boolean('is_overridable_by_category')->default(true);
            $table->boolean('is_overridable_by_business')->default(false);
            $table->text('description')->nullable();
            $table->uuid('updated_by_user_id')->nullable();
            $table->timestampsTz();

            $table->foreign('updated_by_user_id', 'platform_settings_updated_by_fk')
                ->references('id')
                ->on('users')
                ->nullOnDelete();
        });

        DB::statement("
            ALTER TABLE platform_settings
            ADD CONSTRAINT platform_settings_key_check
            CHECK (key ~ '^[a-z][a-z0-9_.]*$')
        ");

        DB::statement("
            ALTER TABLE platform_settings
            ADD CONSTRAINT platform_settings_value_type_check
            CHECK (value_type IN ('boolean', 'integer', 'decimal', 'string', 'array', 'object'))
        ");

        Schema::create('business_category_settings', function (Blueprint $table): void {
            $table->uuid('id')->primary()->default(DB::raw('gen_random_uuid()'));
            $table->uuid('business_category_id');
            $table->string('setting_key', 120);
            $table->jsonb('value_json');
            $table->uuid('updated_by_user_id')->nullable();
            $table->timestampsTz();

            $table->unique(
                ['business_category_id', 'setting_key'],
                'business_category_settings_cat_key_unique',
            );

            $table->foreign('business_category_id', 'business_category_settings_cat_fk')
                ->references('id')
                ->on('business_categories')
                ->restrictOnDelete();

            $table->foreign('setting_key', 'business_category_settings_key_fk')
                ->references('key')
                ->on('platform_settings')
                ->restrictOnDelete();

            $table->foreign('updated_by_user_id', 'business_category_settings_updated_by_fk')
                ->references('id')
                ->on('users')
                ->nullOnDelete();

            $table->index('setting_key', 'business_category_settings_key_index');
        });

        Schema::create('business_settings', function (Blueprint $table): void {
            $table->uuid('id')->primary()->default(DB::raw('gen_random_uuid()'));
            $table->uuid('business_id');
            $table->string('setting_key', 120);
            $table->jsonb('value_json');
            $table->uuid('updated_by_user_id')->nullable();
            $table->timestampsTz();

            $table->unique(
                ['business_id', 'setting_key'],
                'business_settings_biz_key_unique',
            );

            $table->foreign('business_id', 'business_settings_biz_fk')
                ->references('id')
                ->on('businesses')
                ->restrictOnDelete();

            $table->foreign('setting_key', 'business_settings_key_fk')
                ->references('key')
                ->on('platform_settings')
                ->restrictOnDelete();

            $table->foreign('updated_by_user_id', 'business_settings_updated_by_fk')
                ->references('id')
                ->on('users')
                ->nullOnDelete();

            $table->index('setting_key', 'business_settings_key_index');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('business_settings');
        Schema::dropIfExists('business_category_settings');
        Schema::dropIfExists('platform_settings');
    }
};
