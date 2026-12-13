<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::create('rooms', function (Blueprint $table) {
            $table->id();
            $table->string('room_code')->unique();
            $table->string('room_name');
            $table->string('building');
            $table->string('floor');
            $table->unsignedInteger('capacity');
            $table->json('facilities')->default('[]');
            $table->enum('status', ['kosong', 'digunakan'])->default('kosong');
            $table->foreignId('current_user_id')->nullable()->constrained('users')->nullOnDelete();
            $table->text('activity_note')->nullable();
            $table->timestamp('started_at')->nullable();
            $table->string('estimated_end_at')->nullable();
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('rooms');
    }
};
