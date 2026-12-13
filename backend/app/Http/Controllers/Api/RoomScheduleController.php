<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\CourseSchedule;
use App\Models\Room;
use App\Models\RoomSchedule;
use App\Services\ExpireRoomSchedules;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class RoomScheduleController extends Controller
{
    public function index(Request $request, ExpireRoomSchedules $expiration)
    {
        $expiration->run();
        $query = RoomSchedule::with(['room', 'user'])->orderBy('starts_at');

        if ($request->user()->role !== 'admin') {
            $query->where('user_id', $request->user()->id);
        }
        if ($request->filled('date')) {
            $request->validate(['date' => ['date_format:Y-m-d']]);
            $query->whereDate('starts_at', $request->string('date')->toString());
        }

        return response()->json(['data' => $query->get()]);
    }

    public function availableRooms(Request $request, ExpireRoomSchedules $expiration)
    {
        $validated = $request->validate([
            'date' => ['required', 'date_format:Y-m-d', 'after_or_equal:today'],
            'start_time' => ['required', 'date_format:H:i'],
            'end_time' => ['required', 'date_format:H:i'],
        ]);
        [$startsAt, $endsAt] = $this->makeRange($validated);
        if ($endsAt->lessThanOrEqualTo($startsAt)) {
            throw ValidationException::withMessages([
                'end_time' => ['Jam selesai harus lebih besar dari jam mulai.'],
            ]);
        }
        if ($startsAt->lessThanOrEqualTo(now())) {
            throw ValidationException::withMessages([
                'start_time' => ['Jadwal harus dimulai pada waktu yang akan datang.'],
            ]);
        }

        $expiration->run();
        $rooms = Room::query()
            ->where('status', 'kosong')
            ->whereDoesntHave('schedules', function ($query) use ($startsAt, $endsAt) {
                $query->whereIn('status', [RoomSchedule::PENDING, RoomSchedule::VERIFIED])
                    ->where('starts_at', '<', $endsAt)
                    ->where('ends_at', '>', $startsAt);
            })
            ->whereDoesntHave('courseSchedules', function ($query) use ($startsAt, $endsAt) {
                $query->where('day_of_week', $startsAt->dayOfWeekIso)
                    ->whereDate('semester_starts_on', '<=', $startsAt->toDateString())
                    ->whereDate('semester_ends_on', '>=', $startsAt->toDateString())
                    ->where('start_time', '<', $endsAt->format('H:i:s'))
                    ->where('end_time', '>', $startsAt->format('H:i:s'));
            })
            ->orderBy('room_code')
            ->get();

        return response()->json(['data' => $rooms]);
    }

    public function store(Request $request, Room $room)
    {
        $validated = $request->validate([
            'date' => ['required', 'date_format:Y-m-d', 'after_or_equal:today'],
            'start_time' => ['required', 'date_format:H:i'],
            'end_time' => ['required', 'date_format:H:i'],
            'activity_note' => ['required', 'string', 'max:255'],
        ]);
        [$startsAt, $endsAt] = $this->makeRange($validated);
        if ($endsAt->lessThanOrEqualTo($startsAt)) {
            throw ValidationException::withMessages([
                'end_time' => ['Jam selesai harus lebih besar dari jam mulai.'],
            ]);
        }
        if ($startsAt->lessThanOrEqualTo(now())) {
            throw ValidationException::withMessages([
                'start_time' => ['Jadwal harus dimulai pada waktu yang akan datang.'],
            ]);
        }

        $schedule = DB::transaction(function () use ($request, $room, $validated, $startsAt, $endsAt) {
            $student = $request->user()->newQuery()->whereKey($request->user()->id)->lockForUpdate()->firstOrFail();
            $lockedRoom = Room::query()->whereKey($room->id)->lockForUpdate()->firstOrFail();

            if ($student->role !== 'user') {
                abort(403, 'Hanya mahasiswa yang dapat membuat jadwal pengganti.');
            }
            if ($lockedRoom->status !== 'kosong') {
                abort(409, 'Ruangan tidak tersedia.');
            }
            if ($this->hasCourseScheduleConflict($lockedRoom->id, $startsAt, $endsAt)) {
                abort(409, 'Ruangan memiliki jadwal mata kuliah pada waktu tersebut.');
            }
            $conflict = RoomSchedule::query()
                ->whereIn('status', [RoomSchedule::PENDING, RoomSchedule::VERIFIED])
                ->where('starts_at', '<', $endsAt)
                ->where('ends_at', '>', $startsAt)
                ->where(function ($query) use ($lockedRoom, $student) {
                    $query->where('room_id', $lockedRoom->id)
                        ->orWhere('user_id', $student->id);
                })
                ->exists();
            if ($conflict) {
                abort(409, 'Waktu tersebut bertabrakan dengan jadwal aktif Anda atau jadwal ruangan.');
            }

            return RoomSchedule::create([
                'room_id' => $lockedRoom->id,
                'user_id' => $student->id,
                'activity_note' => $validated['activity_note'],
                'starts_at' => $startsAt,
                'ends_at' => $endsAt,
                'status' => RoomSchedule::PENDING,
            ]);
        });

        return response()->json(['data' => $schedule->load(['room', 'user'])], 201);
    }

    public function verify(Request $request, RoomSchedule $schedule, ExpireRoomSchedules $expiration)
    {
        $expiration->run();

        return DB::transaction(function () use ($request, $schedule) {
            $locked = RoomSchedule::query()->whereKey($schedule->id)->lockForUpdate()->firstOrFail();
            $user = $request->user();
            if ($user->role !== 'admin' && $locked->user_id !== $user->id) {
                abort(403, 'Verifikasi hanya dapat dilakukan mahasiswa pemesan atau Admin.');
            }
            if ($locked->status !== RoomSchedule::PENDING) {
                abort(409, 'Jadwal ini tidak lagi menunggu verifikasi.');
            }
            if (now()->lessThan($locked->starts_at)) {
                abort(409, 'Verifikasi baru dapat dilakukan setelah jam mulai.');
            }
            $locked->update([
                'status' => RoomSchedule::VERIFIED,
                'verified_at' => now(),
            ]);
            return response()->json(['data' => $locked->fresh(['room', 'user'])]);
        });
    }

    public function cancel(Request $request, RoomSchedule $schedule)
    {
        if ($request->user()->role !== 'admin' && $schedule->user_id !== $request->user()->id) {
            abort(403, 'Jadwal hanya dapat dibatalkan pemesan atau Admin.');
        }
        if ($schedule->status !== RoomSchedule::PENDING) {
            abort(409, 'Hanya jadwal yang menunggu verifikasi dapat dibatalkan.');
        }
        $schedule->update(['status' => RoomSchedule::CANCELLED]);
        return response()->json(['data' => $schedule->fresh(['room', 'user'])]);
    }

    private function makeRange(array $validated): array
    {
        $timezone = config('app.timezone');
        $startsAt = Carbon::createFromFormat(
            'Y-m-d H:i',
            $validated['date'].' '.$validated['start_time'],
            $timezone,
        );
        $endsAt = Carbon::createFromFormat(
            'Y-m-d H:i',
            $validated['date'].' '.$validated['end_time'],
            $timezone,
        );

        return [$startsAt, $endsAt];
    }

    private function hasCourseScheduleConflict(int $roomId, Carbon $startsAt, Carbon $endsAt): bool
    {
        return CourseSchedule::query()
            ->where('room_id', $roomId)
            ->where('day_of_week', $startsAt->dayOfWeekIso)
            ->whereDate('semester_starts_on', '<=', $startsAt->toDateString())
            ->whereDate('semester_ends_on', '>=', $startsAt->toDateString())
            ->where('start_time', '<', $endsAt->format('H:i:s'))
            ->where('end_time', '>', $startsAt->format('H:i:s'))
            ->exists();
    }
}
