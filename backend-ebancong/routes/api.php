<?php

use App\Http\Controllers\Api\ApiAuthController;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\ApiChildrenController;
use App\Http\Controllers\Api\ApiDailyCheckinController;
use App\Http\Controllers\Api\ApiDailyNoteController;
use App\Http\Controllers\Api\ApiEducationalActivityController;
use App\Http\Controllers\Api\ApiEventController;
use App\Http\Controllers\Api\ApiGrowthRecordController;
use App\Http\Controllers\Api\ApiMaterialController;
use App\Http\Controllers\Api\ApiMenuController;
use App\Http\Controllers\Api\ApiMyChildernController;
use App\Http\Controllers\Api\ApiNewsController;
use App\Http\Controllers\Api\ApiParentController;
use App\Http\Controllers\Api\ApiTaskController;
use App\Http\Controllers\Api\ApiUserController;

// API Resource untuk Children
Route::apiResource('childrens', ApiChildrenController::class);
Route::apiResource('daily_checkins', ApiDailyCheckinController::class);

Route::get('daily_notes/{childId}', [ApiDailyNoteController::class, 'index']);

// Simpan catatan harian baru
Route::post('daily_notes', [ApiDailyNoteController::class, 'store']);

// Ambil satu catatan harian
Route::get('daily_notes/show/{id}', [ApiDailyNoteController::class, 'show']);

// Update catatan harian
Route::post('daily_notes/update/{id}', [ApiDailyNoteController::class, 'update']);

// Hapus catatan harian
Route::delete('daily_notes/{id}', [ApiDailyNoteController::class, 'destroy']);
Route::apiResource('educational_activitys', ApiEducationalActivityController::class);


Route::get('events/upcoming', [ApiEventController::class, 'getUpcomingEvents']);
Route::apiResource('events', ApiEventController::class);
Route::apiResource('materials', ApiMaterialController::class);
Route::apiResource('menus', ApiMenuController::class);
Route::apiResource('parents', ApiParentController::class);
Route::apiResource('tasks', ApiTaskController::class);
Route::apiResource('growth_records', ApiGrowthRecordController::class);
Route::patch('tasks/{id}/complete', [ApiTaskController::class, 'complete']);

Route::apiResource('users', ApiUserController::class);
Route::apiResource('news', ApiNewsController::class);
Route::post('/news/upload', [ApiNewsController::class, 'uploadMedia']);

Route::middleware('auth:sanctum')->get('/my-children', [ApiMyChildernController::class, 'index']);
Route::middleware('auth:sanctum')->get('/my-parent', [ApiParentController::class, 'getMyParent']);

// Auth
Route::post('/login', [ApiAuthController::class, 'login']);
Route::post('/register', [ApiAuthController::class, 'register']);
Route::middleware('auth:sanctum')->get('/user', [ApiAuthController::class, 'user']);