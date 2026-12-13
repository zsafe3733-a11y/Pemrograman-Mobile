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
            $table->boolean('is_program_representative')->default(false);
            $table->string('representative_program', 150)->nullable()->unique();
        });

        DB::table('users')->where('identifier', '25170024')->update([
            'is_program_representative' => true,
            'representative_program' => 'S1 Teknik Informatika',
        ]);
    }

    public function down(): void
    {
        Schema::table('users', function (Blueprint $table) {
            $table->dropUnique(['representative_program']);
            $table->dropColumn([
                'is_program_representative',
                'representative_program',
            ]);
        });
    }
};
