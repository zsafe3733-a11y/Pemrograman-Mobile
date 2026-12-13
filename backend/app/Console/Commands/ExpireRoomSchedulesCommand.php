<?php

namespace App\Console\Commands;

use App\Services\ExpireRoomSchedules;
use Illuminate\Console\Command;

class ExpireRoomSchedulesCommand extends Command
{
    protected $signature = 'room-schedules:expire';

    protected $description = 'Expire unverified room schedules and finish verified schedules';

    public function handle(ExpireRoomSchedules $expiration): int
    {
        $expiration->run();
        return self::SUCCESS;
    }
}
