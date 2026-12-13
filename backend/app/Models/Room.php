<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Room extends Model
{
    protected $fillable = [
        'room_code', 'room_name', 'category', 'building', 'floor', 'capacity',
        'facilities', 'status', 'current_user_id', 'activity_note',
        'started_at', 'estimated_end_at',
    ];

    protected function casts(): array
    {
        return [
            'facilities' => 'array',
            'started_at' => 'datetime',
        ];
    }

    public function currentUser(): BelongsTo
    {
        return $this->belongsTo(User::class, 'current_user_id');
    }

    public function schedules(): HasMany
    {
        return $this->hasMany(RoomSchedule::class);
    }

    public function courseSchedules(): HasMany
    {
        return $this->hasMany(CourseSchedule::class);
    }
}
