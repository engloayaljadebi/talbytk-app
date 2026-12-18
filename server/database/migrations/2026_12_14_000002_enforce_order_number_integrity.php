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

            // Advance sequence to at least the highest existing order_number
            // without ever moving it backwards.
            DB::unprepared(<<<'SQL'
                DO $$
                DECLARE
                    v_max_existing bigint;
                    v_last_val bigint;
                    v_is_called boolean;
                    v_target bigint;
                BEGIN
                    SELECT MAX(substring(order_number FROM 4)::bigint)
                    INTO v_max_existing
                    FROM public.orders
                    WHERE order_number ~ '^TK-[0-9]{12}$';

                    SELECT last_value, is_called
                    INTO v_last_val, v_is_called
                    FROM public.orders_order_number_seq;

                    v_target := GREATEST(
                        COALESCE(v_max_existing, 0),
                        CASE WHEN v_is_called THEN v_last_val ELSE 0 END
                    );

                    IF v_target > 0 THEN
                        PERFORM setval('public.orders_order_number_seq', v_target, true);
                    END IF;
                END $$;
                SQL);

            // Backfill only NULL order_number rows in deterministic order.
            DB::statement(<<<'SQL'
                WITH missing AS (
                    SELECT
                        id,
                        'TK-' || lpad(nextval('public.orders_order_number_seq')::text, 12, '0') AS assigned_order_number
                    FROM public.orders
                    WHERE order_number IS NULL
                    ORDER BY created_at ASC, id ASC
                )
                UPDATE public.orders AS o
                SET order_number = missing.assigned_order_number
                FROM missing
                WHERE o.id = missing.id
                  AND o.order_number IS NULL
                SQL);

            if (DB::table('public.orders')->whereNull('order_number')->exists()) {
                throw new RuntimeException(
                    'Cannot enforce order number integrity while unnumbered orders exist.'
                );
            }

            $hasDuplicates = DB::table('public.orders')
                ->select('order_number')
                ->groupBy('order_number')
                ->havingRaw('COUNT(*) > 1')
                ->exists();

            if ($hasDuplicates) {
                throw new RuntimeException(
                    'Cannot enforce order number integrity because duplicate order numbers exist.'
                );
            }

            $hasInvalidFormat = DB::selectOne(<<<'SQL'
                SELECT EXISTS (
                    SELECT 1
                    FROM public.orders
                    WHERE order_number !~ '^TK-[0-9]{12}$'
                       OR order_number = 'TK-000000000000'
                ) AS invalid_exists
                SQL);

            if ($hasInvalidFormat && $hasInvalidFormat->invalid_exists) {
                throw new RuntimeException(
                    'Cannot enforce order number integrity because invalid order numbers exist.'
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
                DROP TRIGGER IF EXISTS orders_order_number_immutable_trigger
                ON public.orders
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
