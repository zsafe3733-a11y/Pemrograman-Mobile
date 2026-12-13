<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\CourseSchedule;
use App\Models\Room;
use App\Models\RoomSchedule;
use Illuminate\Http\Request;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\Rule;

class RoomController extends Controller
{
    public function index(Request $request)
    {
        $user = $request->user();
        $rooms = Room::with('currentUser')
            ->when($request->filled('status'), fn ($query) => $query->where('status', $request->string('status')))
            ->when($user->role === 'user', fn ($query) => $query->where(function ($scope) use ($user) {
                $scope->where('status', 'kosong')
                    ->orWhere('current_user_id', $user->id);
            }))
            ->when($request->filled('search'), function ($query) use ($request) {
                $search = $request->string('search');
                $query->where(function ($q) use ($search) {
                    $q->where('room_name', 'like', "%{$search}%")
                        ->orWhere('room_code', 'like', "%{$search}%")
                        ->orWhere('building', 'like', "%{$search}%");
                });
            })
            ->orderBy('room_code')
            ->get();

        if ($user->role === 'admin') {
            $now = now();
            $courseSchedules = CourseSchedule::query()
                ->where('day_of_week', $now->dayOfWeekIso)
                ->whereDate('semester_starts_on', '<=', $now->toDateString())
                ->whereDate('semester_ends_on', '>=', $now->toDateString())
                ->where('start_time', '<=', $now->format('H:i:s'))
                ->where('end_time', '>', $now->format('H:i:s'))
                ->get(['room_id', 'course_name'])
                ->keyBy('room_id');
            $verifiedRoomIds = RoomSchedule::query()
                ->where('status', RoomSchedule::VERIFIED)
                ->where('starts_at', '<=', $now)
                ->where('ends_at', '>', $now)
                ->pluck('room_id')
                ->all();

            $rooms->each(function (Room $room) use ($courseSchedules, $verifiedRoomIds): void {
                if ($room->status !== 'kosong') {
                    return;
                }
                $course = $courseSchedules->get($room->id);
                if ($course || in_array($room->id, $verifiedRoomIds, true)) {
                    $room->setAttribute('status', 'digunakan');
                    if ($course) {
                        $room->setAttribute('activity_note', $course->course_name);
                    }
                }
            });
        }

        return response()->json(['data' => $rooms]);
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'room_code' => ['required', 'string', 'unique:rooms,room_code'],
            'room_name' => ['required', 'string'],
            'category' => ['required', Rule::in(['classroom', 'laboratory', 'hall'])],
            'building' => ['required', 'string'],
            'floor' => ['required', 'string'],
            'capacity' => ['required', 'integer', 'min:1'],
            'facilities' => ['array'],
            'status' => [Rule::in(['kosong', 'digunakan'])],
        ]);
        $room = Room::create($validated);
        return response()->json(['data' => $room->load('currentUser')], 201);
    }

    public function update(Request $request, Room $room)
    {
        $validated = $request->validate([
            'room_code' => ['required', 'string', Rule::unique('rooms', 'room_code')->ignore($room->id)],
            'room_name' => ['required', 'string'],
            'category' => ['required', Rule::in(['classroom', 'laboratory', 'hall'])],
            'building' => ['required', 'string'],
            'floor' => ['required', 'string'],
            'capacity' => ['required', 'integer', 'min:1'],
            'facilities' => ['array'],
            'status' => [Rule::in(['kosong', 'digunakan'])],
        ]);
        $room->update($validated);
        return response()->json(['data' => $room->fresh('currentUser')]);
    }

    public function destroy(Room $room)
    {
        $room->delete();
        return response()->json(['message' => 'Ruangan berhasil dihapus.']);
    }

    public function use(Request $request, Room $room)
    {
        $validated = $request->validate([
            'activity_note' => ['required', 'string', 'max:255'],
            'started_at' => ['required', 'date_format:H:i'],
            'estimated_end_at' => ['required', 'date_format:H:i'],
        ]);

        $room = DB::transaction(function () use ($room, $request, $validated) {
            $locked = Room::whereKey($room->id)->lockForUpdate()->first();
            $activeRoom = Room::where('current_user_id', $request->user()->id)
                ->where('status', 'digunakan')
                ->lockForUpdate()
                ->exists();
            if ($activeRoom) {
                abort(409, 'Anda masih menggunakan ruangan lain. Selesaikan penggunaan terlebih dahulu.');
            }
            if ($locked->status === 'digunakan') {
                abort(409, 'Ruangan sudah digunakan.');
            }
            $startedAt = Carbon::createFromFormat('H:i', $validated['started_at']);
            $endedAt = Carbon::createFromFormat('H:i', $validated['estimated_end_at']);
            if ($endedAt->lessThanOrEqualTo($startedAt)) {
                abort(422, 'Waktu selesai harus lebih akhir dari waktu mulai.');
            }
            $locked->update([
                'status' => 'digunakan',
                'current_user_id' => $request->user()->id,
                'activity_note' => $validated['activity_note'],
                'started_at' => $startedAt,
                'estimated_end_at' => $validated['estimated_end_at'],
            ]);
            return $locked;
        });

        return response()->json(['data' => $room->load('currentUser')]);
    }

    public function release(Request $request, Room $room)
    {
        $isOwner = $room->current_user_id === $request->user()->id;
        $isAdmin = $request->user()->role === 'admin';
        if (! $isOwner && ! $isAdmin) {
            abort(403, 'Hanya penghuni ruangan atau admin yang dapat merilis ruangan.');
        }

        $room->update([
            'status' => 'kosong',
            'current_user_id' => null,
            'activity_note' => null,
            'started_at' => null,
            'estimated_end_at' => null,
        ]);
        return response()->json(['data' => $room->fresh('currentUser')]);
    }
}
