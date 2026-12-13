<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\CourseScheduleController;
use App\Http\Controllers\Api\ProfilePhotoController;
use App\Http\Controllers\Api\RoomController;
use App\Http\Controllers\Api\RoomScheduleController;
use App\Http\Controllers\Api\UserController;
use Illuminate\Support\Facades\Route;

Route::post('/login', [AuthController::class, 'login']);

Route::middleware('auth:sanctum')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/me', [AuthController::class, 'me']);
    Route::post('/me/profile-photo', [ProfilePhotoController::class, 'store']);
    Route::get('/course-schedules', [CourseScheduleController::class, 'index']);
    Route::post('/course-schedules', [CourseScheduleController::class, 'store']);
    Route::put('/course-schedules/{courseSchedule}', [CourseScheduleController::class, 'update']);
    Route::delete('/course-schedules/{courseSchedule}', [CourseScheduleController::class, 'destroy']);
    Route::get('/rooms', [RoomController::class, 'index']);
    Route::patch('/rooms/{room}/use', [RoomController::class, 'use']);
    Route::patch('/rooms/{room}/release', [RoomController::class, 'release']);
    Route::get('/rooms/available', [RoomScheduleController::class, 'availableRooms']);
    Route::get('/schedules', [RoomScheduleController::class, 'index']);
    Route::post('/rooms/{room}/schedules', [RoomScheduleController::class, 'store']);
    Route::post('/schedules/{schedule}/verify', [RoomScheduleController::class, 'verify']);
    Route::patch('/schedules/{schedule}/cancel', [RoomScheduleController::class, 'cancel']);

    Route::middleware('admin')->group(function () {
        Route::get('/users', [UserController::class, 'index']);
        Route::post('/users', [UserController::class, 'store']);
        Route::put('/users/{user}', [UserController::class, 'update']);
        Route::delete('/users/{user}', [UserController::class, 'destroy']);
        Route::post('/rooms', [RoomController::class, 'store']);
        Route::put('/rooms/{room}', [RoomController::class, 'update']);
        Route::delete('/rooms/{room}', [RoomController::class, 'destroy']);
    });
});
