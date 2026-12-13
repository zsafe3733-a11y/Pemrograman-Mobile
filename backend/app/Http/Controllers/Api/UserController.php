<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\Rule;
use Illuminate\Validation\ValidationException;

class UserController extends Controller
{
    public function index()
    {
        return response()->json(['data' => User::orderBy('name')->get()]);
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'name' => ['required', 'string'],
            'identifier' => ['required', 'string', 'unique:users,identifier'],
            'email' => ['required', 'email', 'unique:users,email'],
            'password' => ['required', 'string', 'min:6'],
            'role' => [Rule::in(['admin', 'user'])],
            'class_name' => ['nullable', 'string', 'max:100'],
            'study_program' => ['nullable', 'string', 'max:150'],
            'faculty' => ['nullable', 'string', 'max:150'],
            'is_program_representative' => ['boolean'],
        ]);
        $validated['is_program_representative'] =
            $validated['is_program_representative'] ?? false;
        $this->ensureUniqueProgramRepresentative($validated);
        $validated['representative_program'] =
            ($validated['is_program_representative'] ?? false)
                ? ($validated['study_program'] ?? null)
                : null;
        $validated['password'] = Hash::make($validated['password']);
        $user = User::create($validated);
        return response()->json(['data' => $user], 201);
    }

    public function update(Request $request, User $user)
    {
        $validated = $request->validate([
            'name' => ['required', 'string'],
            'identifier' => ['required', 'string', Rule::unique('users', 'identifier')->ignore($user->id)],
            'email' => ['required', 'email', Rule::unique('users', 'email')->ignore($user->id)],
            'password' => ['nullable', 'string', 'min:6'],
            'role' => [Rule::in(['admin', 'user'])],
            'class_name' => ['nullable', 'string', 'max:100'],
            'study_program' => ['nullable', 'string', 'max:150'],
            'faculty' => ['nullable', 'string', 'max:150'],
            'is_program_representative' => ['boolean'],
        ]);
        $isRepresentative =
            ($validated['role'] ?? $user->role) === 'user' &&
            ($validated['is_program_representative']
                ?? $user->is_program_representative);
        $validated['is_program_representative'] = $isRepresentative;
        $this->ensureUniqueProgramRepresentative($validated, $user);
        $studyProgram = $validated['study_program'] ?? $user->study_program;
        $validated['representative_program'] = $isRepresentative
            ? $studyProgram
            : null;
        if (! empty($validated['password'])) {
            $validated['password'] = Hash::make($validated['password']);
        } else {
            unset($validated['password']);
        }
        $user->update($validated);
        return response()->json(['data' => $user]);
    }

    private function ensureUniqueProgramRepresentative(
        array $validated,
        ?User $except = null,
    ): void {
        if (! ($validated['is_program_representative'] ?? false)) {
            return;
        }

        $role = $validated['role'] ?? $except?->role;
        $studyProgram = $validated['study_program'] ?? $except?->study_program;
        if ($role !== 'user' || ! $studyProgram) {
            throw ValidationException::withMessages([
                'is_program_representative' => [
                    'Perwakilan harus memiliki role Mahasiswa dan program studi.',
                ],
            ]);
        }

        $alreadyAssigned = User::query()
            ->where('study_program', $studyProgram)
            ->where('is_program_representative', true)
            ->when($except, fn ($query) => $query->where('id', '!=', $except->id))
            ->exists();
        if ($alreadyAssigned) {
            throw ValidationException::withMessages([
                'is_program_representative' => [
                    'Program studi ini sudah memiliki perwakilan.',
                ],
            ]);
        }
    }

    public function destroy(Request $request, User $user)
    {
        if ($request->user()->id === $user->id) {
            abort(422, 'Admin tidak dapat menghapus akun sendiri.');
        }
        $user->update(['role' => $user->role]);
        $user->rooms()->update([
            'status' => 'kosong',
            'current_user_id' => null,
            'activity_note' => null,
            'started_at' => null,
            'estimated_end_at' => null,
        ]);
        $user->delete();
        return response()->json(['message' => 'Pengguna berhasil dihapus.']);
    }
}
