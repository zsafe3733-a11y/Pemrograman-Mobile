<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

class ProfilePhotoController extends Controller
{
    public function store(Request $request)
    {
        $validated = $request->validate([
            'photo' => ['required', 'image', 'mimes:jpg,jpeg,png,webp', 'max:1024'],
        ]);

        $user = $request->user();
        $path = $validated['photo']->storePublicly(
            "profile-photos/{$user->id}",
            'public',
        );
        if ($path === false) {
            abort(500, 'Foto profil gagal disimpan.');
        }

        $oldPath = $user->profile_photo_path;
        $user->update(['profile_photo_path' => $path]);

        if ($oldPath && $oldPath !== $path && ! Storage::disk('public')->delete($oldPath)) {
            report(new \RuntimeException("Gagal menghapus foto profil lama: {$oldPath}"));
        }

        return response()->json(['data' => $user->fresh()]);
    }
}
