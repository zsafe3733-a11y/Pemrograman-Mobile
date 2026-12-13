<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\CourseSchedule;
use App\Models\Room;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Validation\ValidationException;

class CourseScheduleController extends Controller
{
    public function index(Request $request)
    {
        $user = $request->user();
        $query = CourseSchedule::with(['room', 'representative'])
            ->orderBy('day_of_week')
            ->orderBy('start_time');

        if ($user->role !== 'admin') {
            $query->where('study_program', $user->study_program)
                ->where('class_name', $user->class_name);
        }

        return response()->json(['data' => $query->get()]);
    }

    public function store(Request $request)
    {
        $user = $request->user();
        $this->ensureCanManage($user);
        $validated = $this->validateSchedule($request);
        [$studyProgram, $representative] = $this->programAndRepresentative($user, $validated);
        $this->ensureRoomIsAvailable($validated);

        $schedule = CourseSchedule::create([
            ...$validated,
            'study_program' => $studyProgram,
            'representative_id' => $representative->id,
        ]);

        return response()->json([
            'data' => $schedule->load(['room', 'representative']),
        ], 201);
    }

    public function update(Request $request, CourseSchedule $courseSchedule)
    {
        $user = $request->user();
        $this->ensureCanManage($user, $courseSchedule);
        $validated = $this->validateSchedule($request);
        [$studyProgram, $representative] = $this->programAndRepresentative($user, $validated);
        $this->ensureRoomIsAvailable($validated, $courseSchedule->id);

        $courseSchedule->update([
            ...$validated,
            'study_program' => $studyProgram,
            'representative_id' => $representative->id,
        ]);

        return response()->json([
            'data' => $courseSchedule->fresh(['room', 'representative']),
        ]);
    }

    public function destroy(Request $request, CourseSchedule $courseSchedule)
    {
        $this->ensureCanManage($request->user(), $courseSchedule);
        $courseSchedule->delete();

        return response()->json(['message' => 'Jadwal mata kuliah berhasil dihapus.']);
    }

    private function validateSchedule(Request $request): array
    {
        $validated = $request->validate([
            'study_program' => ['nullable', 'string', 'max:150'],
            'representative_id' => ['nullable', 'integer', 'exists:users,id'],
            'class_name' => ['required', 'string', 'max:100'],
            'course_name' => ['required', 'string', 'max:200'],
            'course_url' => ['nullable', 'url', 'max:255'],
            'lecturer_name' => ['required', 'string', 'max:200'],
            'room_id' => ['required', 'integer', 'exists:rooms,id'],
            'day_of_week' => ['required', 'integer', 'between:1,7'],
            'start_time' => ['required', 'date_format:H:i'],
            'end_time' => ['required', 'date_format:H:i'],
            'semester_starts_on' => ['required', 'date_format:Y-m-d'],
            'semester_ends_on' => ['required', 'date_format:Y-m-d'],
        ]);

        if ($validated['end_time'] <= $validated['start_time']) {
            throw ValidationException::withMessages([
                'end_time' => ['Jam selesai harus lebih besar dari jam mulai.'],
            ]);
        }
        if ($validated['semester_ends_on'] < $validated['semester_starts_on']) {
            throw ValidationException::withMessages([
                'semester_ends_on' => ['Tanggal selesai semester harus setelah tanggal mulai.'],
            ]);
        }

        return $validated;
    }

    private function programAndRepresentative(User $user, array $validated): array
    {
        if ($user->role === 'admin') {
            if (empty($validated['study_program']) || empty($validated['representative_id'])) {
                throw ValidationException::withMessages([
                    'representative_id' => ['Program studi dan perwakilan wajib dipilih.'],
                ]);
            }
            $representative = User::query()
                ->whereKey($validated['representative_id'])
                ->where('study_program', $validated['study_program'])
                ->where('is_program_representative', true)
                ->first();
            if (! $representative) {
                throw ValidationException::withMessages([
                    'representative_id' => ['Pilih perwakilan aktif dari program studi tersebut.'],
                ]);
            }

            return [$validated['study_program'], $representative];
        }

        if (! $user->study_program || ! $user->class_name) {
            abort(422, 'Lengkapi program studi dan kelas pada profil sebelum mengelola jadwal.');
        }

        return [$user->study_program, $user];
    }

    private function ensureCanManage(User $user, ?CourseSchedule $schedule = null): void
    {
        if ($user->role === 'admin') {
            return;
        }
        if (! $user->is_program_representative) {
            abort(403, 'Hanya perwakilan program studi yang dapat mengelola jadwal kuliah.');
        }
        if ($schedule && $schedule->study_program !== $user->study_program) {
            abort(403, 'Perwakilan hanya dapat mengelola jadwal program studinya.');
        }
    }

    private function ensureRoomIsAvailable(array $validated, ?int $ignoreId = null): void
    {
        $conflict = CourseSchedule::query()
            ->where('room_id', $validated['room_id'])
            ->where('day_of_week', $validated['day_of_week'])
            ->whereDate('semester_starts_on', '<=', $validated['semester_ends_on'])
            ->whereDate('semester_ends_on', '>=', $validated['semester_starts_on'])
            ->where('start_time', '<', $validated['end_time'])
            ->where('end_time', '>', $validated['start_time'])
            ->when($ignoreId, fn ($query) => $query->where('id', '!=', $ignoreId))
            ->exists();

        if ($conflict) {
            throw ValidationException::withMessages([
                'room_id' => ['Ruangan sudah memiliki jadwal mata kuliah yang bertabrakan.'],
            ]);
        }

        $room = Room::findOrFail($validated['room_id']);
        if ($room->status === 'digunakan') {
            throw ValidationException::withMessages([
                'room_id' => ['Ruangan sedang digunakan dan tidak dapat dijadwalkan.'],
            ]);
        }
    }
}
