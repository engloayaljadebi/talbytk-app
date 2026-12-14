<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        if (DB::connection()->getDriverName() !== 'pgsql') {
            throw new RuntimeException(
                'Order reference numbers require PostgreSQL.'
            );
        }

        DB::statement(<<<'SQL'
            CREATE SEQUENCE public.orders_order_number_seq
                AS bigint
                INCREMENT BY 1
                MINVALUE 1
                MAXVALUE 999999999999
                START WITH 1
                CACHE 1
                NO CYCLE
            SQL);

        // Existing orders remain nullable until the backfill is complete.
        DB::statement(<<<'SQL'
            ALTER TABLE public.orders
                ADD COLUMN order_number varchar(15)
            SQL);

        DB::statement(<<<'SQL'
            ALTER SEQUENCE public.orders_order_number_seq
                OWNED BY public.orders.order_number
            SQL);

        DB::statement(<<<'SQL'
            ALTER TABLE public.orders
                ALTER COLUMN order_number
                SET DEFAULT (
                    'TK-' ||
                    lpad(
                        nextval(
                            'public.orders_order_number_seq'::regclass
                        )::text,
                        12,
                        '0'
                    )
                )
            SQL);

        DB::statement(<<<'SQL'
            ALTER TABLE public.orders
                ADD CONSTRAINT orders_order_number_format_check
                CHECK (
                    order_number IS NULL
                    OR (
                        order_number ~ '^TK-[0-9]{12}$'
                        AND order_number <> 'TK-000000000000'
                    )
                )
            SQL);

        DB::statement(<<<'SQL'
            ALTER TABLE public.orders
                ADD CONSTRAINT orders_order_number_unique
                UNIQUE (order_number)
            SQL);
    }

    public function down(): void
    {
        if (DB::connection()->getDriverName() !== 'pgsql') {
            throw new RuntimeException(
                'Order reference numbers require PostgreSQL.'
            );
        }

        DB::transaction(function (): void {
            DB::statement(
                'LOCK TABLE public.orders IN ACCESS EXCLUSIVE MODE'
            );

            if (DB::table('public.orders')->whereNotNull('order_number')->exists()) {
                throw new RuntimeException(
                    'Rollback blocked because assigned order numbers exist.'
                );
            }

            DB::statement(<<<'SQL'
                ALTER TABLE public.orders
                    DROP CONSTRAINT orders_order_number_unique,
                    DROP CONSTRAINT orders_order_number_format_check,
                    DROP COLUMN order_number
                SQL);

            // PostgreSQL drops the sequence owned by the removed column.
        });
    }
};
