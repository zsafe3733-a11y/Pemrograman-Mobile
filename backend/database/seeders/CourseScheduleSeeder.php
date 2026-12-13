<?php

namespace Database\Seeders;

use App\Models\CourseSchedule;
use App\Models\Room;
use App\Models\User;
use Illuminate\Database\Seeder;

class CourseScheduleSeeder extends Seeder
{
    public function run(): void
    {
        $representative = User::where('identifier', '25170024')->firstOrFail();
        $semesterStart = '2026-08-21';
        $semesterEnd = '2027-01-22';
        $courseSchedules = [
            ['PEMROGRAMAN WEB LANJUT', 'https://edlink.id/panel/classes/2208534/', 'ZAENUL ARIF', 'LAB KPA 124', 5, '13:00', '15:30'],
            ['PEMROGRAMAN MOBILE LANJUT', 'https://edlink.id/panel/classes/2208442/', 'EKO BUDIHARTONO', 'LAB KPA 124', 5, '08:00', '10:30'],
            ['SISTEM BASIS DATA LANJUT', 'https://edlink.id/panel/classes/2208391/', 'AANG ALIM MURTOPO', 'LAB KPA 124', 4, '08:00', '10:30'],
            ['KALKULUS', 'https://edlink.id/panel/classes/2208363/', 'Nursiwi Awalia Novi, S.Si., S.Pd., M.Pd.', 'KPA 209', 3, '13:00', '15:30'],
            ['STRUKTUR DATA', 'https://edlink.id/panel/classes/2208305/', 'ULIL ALBAB', 'LAB KPA 123', 3, '10:00', '12:45'],
            ['LOGIKA INFORMATIKA', 'https://edlink.id/panel/classes/2208248/', 'Nursiwi Awalia Novi, S.Si., S.Pd., M.Pd.', 'KPA 109', 2, '13:00', '14:45'],
            ['BAHASA INGGRIS LANJUT', 'https://edlink.id/panel/classes/2208207/', 'SYAEFANI ARIF ROMADHON', 'KPA 110', 2, '10:30', '13:00'],
            ['DASAR JARINGAN KOMPUTER DAN LAN', 'https://edlink.id/panel/classes/2208163/', 'ZAENUL ARIF', 'LAB KPA 123', 1, '08:00', '10:30'],
        ];

        foreach ($courseSchedules as [$course, $url, $lecturer, $roomCode, $day, $start, $end]) {
            $room = Room::where('room_code', $roomCode)->firstOrFail();
            CourseSchedule::updateOrCreate(
                [
                    'study_program' => $representative->study_program,
                    'class_name' => '3A',
                    'course_name' => $course,
                    'day_of_week' => $day,
                    'semester_starts_on' => $semesterStart,
                ],
                [
                    'course_url' => $url,
                    'lecturer_name' => $lecturer,
                    'room_id' => $room->id,
                    'start_time' => $start,
                    'end_time' => $end,
                    'semester_ends_on' => $semesterEnd,
                    'representative_id' => $representative->id,
                ],
            );
        }
    }
}
