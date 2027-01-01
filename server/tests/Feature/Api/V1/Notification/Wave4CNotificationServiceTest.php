<?php

declare(strict_types=1);

namespace Tests\Feature\Api\V1\Notification;

use App\Models\User;
use App\Services\Notification\NotificationService;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Tests\TestCase;

final class Wave4CNotificationServiceTest extends TestCase
{
    use RefreshDatabase;

    public function test_paginate_for_user_has_deterministic_order_when_created_at_matches(): void
    {
        $user = User::factory()->create(['status' => 'active']);
        $sameTimestamp = now()->startOfSecond();

        $ids = [];
        for ($i = 0; $i < 6; $i++) {
            $id = (string) Str::uuid();
            $ids[] = $id;
            DB::table('notifications')->insert([
                'id' => $id,
                'type' => 'order_response_received',
                'notifiable_type' => User::class,
                'notifiable_id' => $user->id,
                'data' => json_encode(['title' => "N{$i}", 'body' => 'Body', 'data' => []]),
                'read_at' => null,
                'created_at' => $sameTimestamp,
                'updated_at' => $sameTimestamp,
            ]);
        }

        rsort($ids);

        $service = app(NotificationService::class);
        $page1 = $service->paginateForUser($user, page: 1, perPage: 3);
        $page2 = $service->paginateForUser($user, page: 2, perPage: 3);

        $actualIds = array_merge(
            $page1->getCollection()->pluck('id')->all(),
            $page2->getCollection()->pluck('id')->all(),
        );

        $this->assertSame($ids, $actualIds);
        $this->assertCount(6, array_unique($actualIds));
    }

    public function test_mark_all_read_returns_actual_unread_count(): void
    {
        $user = User::factory()->create(['status' => 'active']);
        $otherUser = User::factory()->create(['status' => 'active']);

        foreach ([$user, $user, $otherUser] as $recipient) {
            DB::table('notifications')->insert([
                'id' => (string) Str::uuid(),
                'type' => 'order_response_received',
                'notifiable_type' => User::class,
                'notifiable_id' => $recipient->id,
                'data' => json_encode(['title' => 'T', 'body' => 'B', 'data' => []]),
                'read_at' => null,
                'created_at' => now(),
                'updated_at' => now(),
            ]);
        }

        $service = app(NotificationService::class);
        $result = $service->markAllRead($user);

        $this->assertSame(2, $result['updated_count']);
        $this->assertSame($service->unreadCountForUser($user), $result['unread_count']);
        $this->assertSame(0, $result['unread_count']);
        $this->assertSame(1, $service->unreadCountForUser($otherUser));
    }
}
