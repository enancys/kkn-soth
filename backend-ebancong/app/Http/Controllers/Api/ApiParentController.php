<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\Parents;
use App\Models\User;
use Illuminate\Support\Facades\Validator;
use Illuminate\Support\Facades\Storage;

class ApiParentController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        // Ambil semua parents beserta user dan children
        $parents = Parents::with(['user', 'children'])->get();

        return response()->json([
            'success' => true,
            'data' => $parents
        ]);
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'user_id' => 'required|exists:users,id',
            'parent_name' => 'required|string|max:255',
            'greeting_name' => 'nullable|string|max:255',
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
            $path = $request->file('profile_picture')->store('parents', 'public');
            $data['profile_picture'] = $path;
        }

        $parent = Parents::create($data);

        return response()->json([
            'success' => true,
            'data' => $parent
        ], 201);
    }

    /**
     * Display the specified resource.
     */
    public function show($id)
    {
        $parent = Parents::with(['user', 'children'])->find($id);

        if (!$parent) {
            return response()->json([
                'success' => false,
                'message' => 'Parent not found'
            ], 404);
        }

        return response()->json([
            'success' => true,
            'data' => $parent
        ]);
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, $id)
    {
        $parent = Parents::find($id);

        if (!$parent) {
            return response()->json([
                'success' => false,
                'message' => 'Parent not found'
            ], 404);
        }

        $validator = Validator::make($request->all(), [
            'user_id' => 'sometimes|exists:users,id',
            'parent_name' => 'sometimes|string|max:255',
            'greeting_name' => 'nullable|string|max:255',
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
            if ($parent->profile_picture) {
                Storage::disk('public')->delete($parent->profile_picture);
            }
            $path = $request->file('profile_picture')->store('parents', 'public');
            $data['profile_picture'] = $path;
        }

        $parent->update($data);

        return response()->json([
            'success' => true,
            'data' => $parent
        ]);
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy($id)
    {
        $parent = Parents::find($id);

        if (!$parent) {
            return response()->json([
                'success' => false,
                'message' => 'Parent not found'
            ], 404);
        }

        if ($parent->profile_picture) {
            Storage::disk('public')->delete($parent->profile_picture);
        }

        $parent->delete();

        return response()->json([
            'success' => true,
            'message' => 'Parent deleted successfully'
        ]);
    }

    public function getMyParent(Request $request)
    {
        $parent = Parents::where('user_id', $request->user()->id)->first();

        return response()->json([
            'success' => true,
            'data' => $parent
        ]);
    }

}
