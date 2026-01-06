<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\EducationalActivity;
use App\Models\Children;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;
use Illuminate\Support\Facades\Log;


class ApiEducationalActivityController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        $activities = EducationalActivity::with('child')->get();
        return response()->json([
            'status' => 'success',
            'data' => $activities
        ]);
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
    {
        Log::info('🎯 Educational Activity Store Method Called');
        Log::info('Request Data:', $request->all());
        Log::info('Request Headers:', $request->headers->all());

        try {
            $validated = $request->validate([
                'child_id' => 'required|exists:childrens,id',
                'title' => 'required|string|max:255',
                'description' => 'nullable|string',
                'date' => 'required|date',
                'location' => 'nullable|string|max:255',
                'photo' => 'nullable|image|max:2048',
            ]);

            Log::info('✅ Validation Passed:', $validated);

            $data = $validated;

            // Upload foto jika ada
            if ($request->hasFile('photo')) {
                $file = $request->file('photo');
                $filename = Str::slug($validated['title']) . '_' . time() . '.' . $file->getClientOriginalExtension();
                $path = $file->storeAs('public/educational_activities', $filename);
                $data['photo'] = $path;
                Log::info('📸 Photo Uploaded:', ['path' => $path]);
            }

            Log::info('📝 Creating activity with data:', $data);

            $activity = EducationalActivity::create($data);

            Log::info('✅ Activity Created Successfully:', ['id' => $activity->id, 'title' => $activity->title]);

            return response()->json([
                'status' => 'success',
                'message' => 'Educational activity created',
                'data' => $activity
            ], 201);

        } catch (\Illuminate\Validation\ValidationException $e) {
            Log::error('❌ Validation Error:', $e->errors());
            return response()->json([
                'status' => 'error',
                'message' => 'Validation failed',
                'errors' => $e->errors()
            ], 422);
        } catch (\Exception $e) {
            Log::error('💥 Server Error:', [
                'message' => $e->getMessage(),
                'file' => $e->getFile(),
                'line' => $e->getLine(),
                'trace' => $e->getTraceAsString()
            ]);
            return response()->json([
                'status' => 'error',
                'message' => 'Server Error: ' . $e->getMessage()
            ], 500);
        }
    }
    /**
     * Display the specified resource.
     */
    public function show(string $id)
    {
        $activity = EducationalActivity::with('child')->find($id);

        if (!$activity) {
            return response()->json([
                'status' => 'error',
                'message' => 'Activity not found'
            ], 404);
        }

        return response()->json([
            'status' => 'success',
            'data' => $activity
        ]);
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, string $id)
    {
        $activity = EducationalActivity::find($id);

        if (!$activity) {
            return response()->json([
                'status' => 'error',
                'message' => 'Activity not found'
            ], 404);
        }

        $validated = $request->validate([
            'child_id' => 'sometimes|exists:children,id',
            'title' => 'sometimes|string|max:255',
            'description' => 'nullable|string',
            'date' => 'sometimes|date',
            'location' => 'nullable|string|max:255',
            'photo' => 'nullable|image|max:2048',
        ]);

        // Upload foto baru jika ada
        if ($request->hasFile('photo')) {
            // Hapus foto lama jika ada
            if ($activity->photo) {
                Storage::delete($activity->photo);
            }
            $file = $request->file('photo');
            $filename = Str::slug($validated['title'] ?? $activity->title) . '_' . time() . '.' . $file->getClientOriginalExtension();
            $path = $file->storeAs('public/educational_activities', $filename);
            $validated['photo'] = $path;
        }

        $activity->update($validated);

        return response()->json([
            'status' => 'success',
            'message' => 'Educational activity updated',
            'data' => $activity
        ]);
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(string $id)
    {
        $activity = EducationalActivity::find($id);

        if (!$activity) {
            return response()->json([
                'status' => 'error',
                'message' => 'Activity not found'
            ], 404);
        }

        // Hapus foto jika ada
        if ($activity->photo) {
            Storage::delete($activity->photo);
        }

        $activity->delete();

        return response()->json([
            'status' => 'success',
            'message' => 'Educational activity deleted'
        ]);
    }
}
