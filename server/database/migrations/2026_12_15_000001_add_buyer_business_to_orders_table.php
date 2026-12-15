<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('orders', function (Blueprint $table): void {
            $table->foreignUuid('buyer_business_id')
                ->nullable()
                ->after('user_id')
                ->constrained('businesses')
                ->nullOnDelete();
            $table->string('buyer_business_name', 255)
                ->nullable()
                ->after('buyer_business_id');
        });
    }

    public function down(): void
    {
        Schema::table('orders', function (Blueprint $table): void {
            $table->dropConstrainedForeignId('buyer_business_id');
            $table->dropColumn('buyer_business_name');
        });
    }
};
