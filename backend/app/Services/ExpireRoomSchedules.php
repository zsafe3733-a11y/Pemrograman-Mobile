<?php

namespace App\Services;

use App\Models\RoomSchedule;
use Illuminate\Support\Facades\DB;

class ExpireRoomSchedules
{
    public function run(): void
    {
        $now = now();

        DB::transaction(function () use ($now): void {
            RoomSchedule::query()
                ->where('status', RoomSchedule::PENDING)
                ->where(function ($query) use ($now) {
                    $query->where('ends_at', '<=', $now)
                        ->orWhere('starts_at', '<=', $now->copy()->subMinutes(15));
                })
                ->update(['status' => RoomSchedule::EXPIRED, 'updated_at' => $now]);

            RoomSchedule::query()
                ->where('status', RoomSchedule::VERIFIED)
                ->where('ends_at', '<=', $now)
                ->update(['status' => RoomSchedule::COMPLETED, 'updated_at' => $now]);
        });
    }
}
