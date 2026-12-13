<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class CourseSchedule extends Model
{
    protected $fillable = [
        'study_program',
        'class_name',
        'course_name',
        'course_url',
        'lecturer_name',
        'room_id',
        'day_of_week',
        'start_time',
        'end_time',
        'semester_starts_on',
        'semester_ends_on',
        'representative_id',
    ];

    protected function casts(): array
    {
        return [
            'day_of_week' => 'integer',
            'semester_starts_on' => 'date:Y-m-d',
            'semester_ends_on' => 'date:Y-m-d',
        ];
    }

    public function room(): BelongsTo
    {
        return $this->belongsTo(Room::class);
    }

    public function representative(): BelongsTo
    {
        return $this->belongsTo(User::class, 'representative_id');
    }
}
