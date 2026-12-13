<?php

namespace Tests\Feature;

use App\Models\Room;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Carbon;
use Database\Seeders\DatabaseSeeder;
use Tests\TestCase;

class CourseScheduleTest extends TestCase
{
    use RefreshDatabase;

    public function test_seeded_representative_gets_all_eight_semester_courses(): void
    {
        $this->seed(DatabaseSeeder::class);

        $representative = User::where('identifier', '25170024')->firstOrFail();
        $this->assertTrue($representative->is_program_representative);
        $this->assertSame(
            8,
            $representative->representedCourseSchedules()->count(),
        );
        $this->assertSame(
            '2026-08-21',
            $representative->representedCourseSchedules()->first()->semester_starts_on->format('Y-m-d'),
        );
    }

    public function test_program_representative_can_add_course_and_block_room_availability(): void
    {
        $representative = User::factory()->create([
            'role' => 'user',
            'identifier' => '25170024',
            'study_program' => 'S1 Teknik Informatika',
            'class_name' => '3A',
            'is_program_representative' => true,
        ]);
        $room = Room::create([
            'room_code' => 'KPA 101',
            'room_name' => 'Ruang Kelas KPA 101',
            'category' => 'classroom',
            'building' => 'Gedung KPA',
            'floor' => '1',
            'capacity' => 30,
            'facilities' => [],
            'status' => 'kosong',
        ]);
        $date = now()->addDay()->toDateString();
        $semesterEnd = Carbon::parse($date)->addMonths(2)->toDateString();
        $day = Carbon::parse($date)->dayOfWeekIso;

        $this->actingAs($representative)
            ->postJson('/api/course-schedules', [
                'class_name' => '3A',
                'course_name' => 'Pemrograman Web',
                'lecturer_name' => 'Dosen Kampus',
                'room_id' => $room->id,
                'day_of_week' => $day,
                'start_time' => '08:00',
                'end_time' => '10:00',
                'semester_starts_on' => $date,
                'semester_ends_on' => $semesterEnd,
            ])
            ->assertCreated()
            ->assertJsonPath('data.room.room_code', 'KPA 101');

        $this->actingAs($representative)
            ->getJson('/api/rooms/available?date='.$date.'&start_time=08%3A30&end_time=09%3A00')
            ->assertOk()
            ->assertJsonCount(0, 'data');
    }

    public function test_only_a_program_representative_can_manage_course_schedules(): void
    {
        $student = User::factory()->create([
            'role' => 'user',
            'study_program' => 'S1 Teknik Informatika',
            'class_name' => '3A',
            'is_program_representative' => false,
        ]);

        $this->actingAs($student)
            ->postJson('/api/course-schedules', [])
            ->assertForbidden();
    }

    public function test_each_program_can_have_only_one_representative(): void
    {
        $admin = User::factory()->create(['role' => 'admin']);
        User::factory()->create([
            'role' => 'user',
            'identifier' => 'STUDENT001',
            'study_program' => 'S1 Teknik Informatika',
            'is_program_representative' => true,
            'representative_program' => 'S1 Teknik Informatika',
        ]);
        $student = User::factory()->create([
            'role' => 'user',
            'identifier' => 'STUDENT002',
            'study_program' => 'S1 Teknik Informatika',
            'is_program_representative' => false,
        ]);

        $this->actingAs($admin)
            ->putJson('/api/users/'.$student->id, [
                'name' => $student->name,
                'identifier' => $student->identifier,
                'email' => $student->email,
                'role' => 'user',
                'study_program' => 'S1 Teknik Informatika',
                'class_name' => '3A',
                'is_program_representative' => true,
            ])
            ->assertUnprocessable()
            ->assertJsonValidationErrors('is_program_representative');
    }
}
