<?php

namespace Database\Seeders;

use App\Models\Room;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        User::updateOrCreate(
            ['email' => 'admin@uhn.ac.id'],
            [
                'name' => 'Administrator UHN',
                'identifier' => 'ADMIN001',
                'password' => Hash::make('pascalisroot'),
                'role' => 'admin',
            ],
        );

        User::updateOrCreate(
            ['identifier' => '25170024'],
            [
                'name' => 'Pascal Alshipa',
                'email' => 'pascalalshipa@gmail.com',
                'password' => Hash::make('pascalisroot'),
                'role' => 'user',
                'class_name' => '3A',
                'study_program' => 'S1 Teknik Informatika',
                'faculty' => 'Sains Dan teknologi',
                'is_program_representative' => true,
                'representative_program' => 'S1 Teknik Informatika',
            ],
        );

        $rooms = [];
        $id = 1;
        $addRoom = function (string $code, string $name, int $floor, string $category) use (&$rooms, &$id): void {
            $rooms[] = [
                'id' => $id++,
                'room_code' => $code,
                'room_name' => $name,
                'category' => $category,
                'building' => 'Gedung KPA',
                'floor' => (string) $floor,
                'capacity' => 0,
                'facilities' => json_encode([]),
                'status' => 'kosong',
                'current_user_id' => null,
                'activity_note' => null,
                'started_at' => null,
                'estimated_end_at' => null,
                'created_at' => now(),
                'updated_at' => now(),
            ];
        };

        for ($number = 101; $number <= 120; $number++) {
            $code = "KPA {$number}";
            $addRoom($code, "Ruang Kelas {$code}", 1, 'classroom');
        }
        for ($number = 121; $number <= 124; $number++) {
            $code = "LAB KPA {$number}";
            $addRoom($code, "Laboratorium KPA {$number}", 1, 'laboratory');
        }
        for ($number = 201; $number <= 220; $number++) {
            $code = "KPA {$number}";
            $addRoom($code, "Ruang Kelas {$code}", 2, 'classroom');
        }
        $addRoom('AULA', 'Aula Kampus Pendidikan', 2, 'hall');

        DB::transaction(function () use ($rooms): void {
            Room::query()->delete();
            DB::table('rooms')->insert($rooms);
        });
        $this->call(CourseScheduleSeeder::class);
    }
}
