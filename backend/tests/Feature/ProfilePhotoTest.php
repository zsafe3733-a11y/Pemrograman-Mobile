<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Http\UploadedFile;
use Illuminate\Support\Facades\Storage;
use Tests\TestCase;

class ProfilePhotoTest extends TestCase
{
    use RefreshDatabase;

    public function test_students_and_admins_can_upload_profile_photos(): void
    {
        Storage::fake('public');

        foreach (['user', 'admin'] as $role) {
            $user = User::factory()->create(['role' => $role]);

            $response = $this->actingAs($user)->postJson('/api/me/profile-photo', [
                'photo' => $this->fakePng("{$role}.png"),
            ]);

            $response->assertOk()
                ->assertJsonPath('data.id', $user->id);

            $path = $response->json('data.profile_photo_path');
            $this->assertNotEmpty($path);
            Storage::disk('public')->assertExists($path);
        }
    }

    public function test_profile_photo_larger_than_one_megabyte_is_rejected(): void
    {
        Storage::fake('public');
        $user = User::factory()->create(['role' => 'user']);

        $this->actingAs($user)
            ->postJson('/api/me/profile-photo', [
                'photo' => $this->fakePng('large.png', 1025 * 1024),
            ])
            ->assertUnprocessable()
            ->assertJsonValidationErrors('photo');
    }

    private function fakePng(string $name, int $size = 0): UploadedFile
    {
        $png = base64_decode(
            'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+/l3sAAAAASUVORK5CYII=',
        );
        $content = $size > strlen($png)
            ? $png.str_repeat("\0", $size - strlen($png))
            : $png;

        return UploadedFile::fake()->createWithContent($name, $content);
    }
}
