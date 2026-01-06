<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Parents;
use Illuminate\Http\Request;

class ApiMyChildernController extends Controller
{
    /**
     * Display a listing of the resource.
     */

    public function index(Request $request)
    {
        // Ambil parent berdasarkan user yang login
        $parent = Parents::where('user_id', $request->user()->id)->first();

        // Jika parent belum dibuat
        if (!$parent) {
            return response()->json([
                'success' => true,
                'message' => 'Parent belum memiliki data',
                'data' => []
            ], 200);
        }

        // Ambil children dengan relasi lengkap
        $children = $parent->children()->with(['tasks', 'dailyCheckins'])->get();

        return response()->json([
            'success' => true,
            'data' => $children
        ], 200);
    }
    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
    {
        //
    }

    /**
     * Display the specified resource.
     */
    public function show(string $id)
    {
        //
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, string $id)
    {
        //
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(string $id)
    {
        //
    }
}
