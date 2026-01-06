<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\Children;
use App\Models\Parents;
use Illuminate\Support\Facades\Validator;

class ApiChildrenController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        // Ambil semua anak beserta parent, tasks, dan daily checkins
        $children = Children::with(['parent', 'tasks', 'dailyCheckins'])->get();
        return response()->json([
            'success' => true,
            'data' => $children
        ]);
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
    {
        // Validasi input
        $validator = Validator::make($request->all(), [
            'parent_id' => 'required|exists:parents,id',
            'name' => 'required|string|max:255',
            'age' => 'nullable|integer|min:0',
            'class' => 'nullable|string|max:50',
            'profile_picture' => 'nullable|image|max:2048', // opsional upload gambar
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'errors' => $validator->errors()
            ], 422);
        }

        // Simpan gambar jika ada
        $data = $request->all();
        if ($request->hasFile('profile_picture')) {
            $path = $request->file('profile_picture')->store('children', 'public');
            $data['profile_picture'] = $path;
        }

        $child = Children::create($data);

        return response()->json([
            'success' => true,
            'data' => $child
        ], 201);
    }

    /**
     * Display the specified resource.
     */
    public function show($id)
    {
        $child = Children::with(['parent', 'tasks', 'dailyCheckins'])->find($id);
        if (!$child) {
            return response()->json([
                'success' => false,
                'message' => 'Child not found'
            ], 404);
        }

        return response()->json([
            'success' => true,
            'data' => $child
        ]);
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, $id)
    {
        $child = Children::find($id);
        if (!$child) {
            return response()->json([
                'success' => false,
                'message' => 'Child not found'
            ], 404);
        }

        $validator = Validator::make($request->all(), [
            'parent_id' => 'sometimes|exists:parents,id',
            'name' => 'sometimes|string|max:255',
            'age' => 'nullable|integer|min:0',
            'class' => 'nullable|string|max:50',
            'profile_picture' => 'nullable|image|max:2048',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'errors' => $validator->errors()
            ], 422);
        }

        $data = $request->all();
        if ($request->hasFile('profile_picture')) {
            $path = $request->file('profile_picture')->store('children', 'public');
            $data['profile_picture'] = $path;
        }

        $child->update($data);

        return response()->json([
            'success' => true,
            'data' => $child
        ]);
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy($id)
    {
        $child = Children::find($id);
        if (!$child) {
            return response()->json([
                'success' => false,
                'message' => 'Child not found'
            ], 404);
        }

        $child->delete();

        return response()->json([
            'success' => true,
            'message' => 'Child deleted successfully'
        ]);
    }
}
