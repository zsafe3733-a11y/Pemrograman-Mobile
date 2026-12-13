<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->string('class_name', 100)->nullable();
            $table->string('study_program', 150)->nullable();
            $table->string('faculty', 150)->nullable();
        });

        DB::table('users')->where('identifier', '25170024')->update([
            'name' => 'Pascal Alshipa',
            'email' => 'pascalalshipa@gmail.com',
            'class_name' => '3A',
            'study_program' => 'S1 Teknik Informatika',
            'faculty' => 'Sains Dan teknologi',
        ]);
    }

    public function down(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->dropColumn(['class_name', 'study_program', 'faculty']);
        });
    }
};
