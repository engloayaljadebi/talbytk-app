<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

return new class extends Migration
{
    public function up(): void
    {
        if (DB::connection()->getDriverName() !== 'pgsql') {
            throw new RuntimeException(
                'Order number integrity requires PostgreSQL.'
            );
        }

        DB::transaction(function (): void {
            DB::statement(
                'LOCK TABLE public.orders IN ACCESS EXCLUSIVE MODE'
            );

            if (DB::table('public.orders')->whereNull('order_number')->exists()) {
                throw new RuntimeException(
                    'Cannot enforce order number integrity while unnumbered orders exist.'
                );
            }

            DB::statement(<<<'SQL'
                ALTER TABLE public.orders
                    ALTER COLUMN order_number SET NOT NULL
                SQL);

            DB::unprepared(<<<'SQL'
                CREATE OR REPLACE FUNCTION public.orders_prevent_order_number_change()
                RETURNS trigger
                LANGUAGE plpgsql
                SET search_path = pg_catalog
                AS $function$
                BEGIN
                    IF NEW.order_number IS DISTINCT FROM OLD.order_number THEN
                        RAISE EXCEPTION
                            'Order number cannot be changed after assignment.'
                            USING ERRCODE = '23514',
                                  CONSTRAINT = 'orders_order_number_immutable';
                    END IF;

                    RETURN NEW;
                END;
                $function$
                SQL);

            DB::statement(<<<'SQL'
                CREATE TRIGGER orders_order_number_immutable_trigger
                BEFORE UPDATE OF order_number
                ON public.orders
                FOR EACH ROW
                EXECUTE FUNCTION public.orders_prevent_order_number_change()
                SQL);
        });
    }

    public function down(): void
    {
        if (DB::connection()->getDriverName() !== 'pgsql') {
            throw new RuntimeException(
                'Order number integrity requires PostgreSQL.'
            );
        }

        DB::transaction(function (): void {
            DB::statement(
                'LOCK TABLE public.orders IN ACCESS EXCLUSIVE MODE'
            );

            DB::statement(<<<'SQL'
                DROP TRIGGER orders_order_number_immutable_trigger
                ON public.orders
                SQL);

            DB::statement(<<<'SQL'
                DROP FUNCTION public.orders_prevent_order_number_change()
                SQL);

            DB::statement(<<<'SQL'
                ALTER TABLE public.orders
                    ALTER COLUMN order_number DROP NOT NULL
                SQL);
        });
    }
};
