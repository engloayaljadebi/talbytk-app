<?php

namespace Tests\Concerns;

use Illuminate\Foundation\Testing\DatabaseMigrations;
use Illuminate\Support\Facades\DB;
use RuntimeException;

trait CleansOrdersBeforeRollback
{
    use DatabaseMigrations;

    protected function afterRefreshingDatabase(): void
    {
        // Registered before Laravel's migration rollback callback.
        $this->beforeApplicationDestroyed(function (): void {
            $connection = DB::connection();

            if (! app()->environment('testing')
                || $connection->getDriverName() !== 'pgsql'
                || $connection->getDatabaseName() !== 'talbytk_testing') {
                throw new RuntimeException(
                    'Order cleanup requires the testing database.'
                );
            }

            $identity = $connection->selectOne(
                'SELECT current_database() AS database_name'
            );

            if ($identity->database_name !== 'talbytk_testing') {
                throw new RuntimeException(
                    'Unexpected database during test cleanup.'
                );
            }

            if ($connection->getSchemaBuilder()->hasTable('orders')) {
                $connection->statement(
                    'TRUNCATE TABLE public.orders CASCADE'
                );
            }
        });
    }
}
