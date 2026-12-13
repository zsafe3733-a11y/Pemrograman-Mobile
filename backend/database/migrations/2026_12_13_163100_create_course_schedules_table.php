<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('course_schedules', function (Blueprint $table) {
            $table->id();
            $table->string('study_program', 150);
            $table->string('class_name', 100);
            $table->string('course_name', 200);
            $table->string('course_url')->nullable();
            $table->string('lecturer_name', 200);
            $table->foreignId('room_id')->constrained()->cascadeOnDelete();
            $table->unsignedTinyInteger('day_of_week');
            $table->time('start_time');
            $table->time('end_time');
            $table->date('semester_starts_on');
            $table->date('semester_ends_on');
            $table->foreignId('representative_id')->constrained('users')->cascadeOnDelete();
            $table->timestamps();
            $table->index([
                'study_program',
                'class_name',
                'day_of_week',
                'semester_starts_on',
                'semester_ends_on',
            ], 'course_schedule_lookup_index');
            $table->index(['room_id', 'day_of_week', 'start_time', 'end_time']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('course_schedules');
    }
};
