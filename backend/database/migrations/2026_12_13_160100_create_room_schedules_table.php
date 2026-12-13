<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('room_schedules', function (Blueprint $table) {
            $table->id();
            $table->foreignId('room_id')->constrained()->cascadeOnDelete();
            $table->foreignId('user_id')->constrained()->cascadeOnDelete();
            $table->string('activity_note');
            $table->dateTime('starts_at');
            $table->dateTime('ends_at');
            $table->enum('status', ['pending_verification', 'verified', 'expired', 'completed', 'cancelled'])
                ->default('pending_verification');
            $table->dateTime('verified_at')->nullable();
            $table->timestamps();

            $table->index(['room_id', 'status', 'starts_at', 'ends_at']);
            $table->index(['user_id', 'status', 'starts_at', 'ends_at']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('room_schedules');
    }
};
