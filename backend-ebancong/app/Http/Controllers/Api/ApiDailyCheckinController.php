<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\DailyCheckin;
use App\Models\Children;
use Illuminate\Support\Facades\Validator;

class ApiDailyCheckinController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        // Ambil semua daily checkin beserta info anak
        $checkins = DailyCheckin::with('child')->get();

        return response()->json([
            'success' => true,
            'data' => $checkins
        ]);
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'child_id' => 'required|exists:childrens,id',
            'date' => 'required|date',
            'status' => 'required|string|in:present,absent,latesick', // sesuaikan status
            'notes' => 'nullable|string',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'errors' => $validator->errors()
            ], 422);
        }

        $checkin = DailyCheckin::create($request->all());

        return response()->json([
            'success' => true,
            'data' => $checkin
        ], 201);
    }

    /**
     * Display the specified resource.
     */
    public function show($id)
    {
        $checkin = DailyCheckin::with('child')->find($id);

        if (!$checkin) {
            return response()->json([
                'success' => false,
                'message' => 'Daily checkin not found'
            ], 404);
        }

        return response()->json([
            'success' => true,
            'data' => $checkin
        ]);
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, $id)
    {
        $checkin = DailyCheckin::find($id);

        if (!$checkin) {
            return response()->json([
                'success' => false,
                'message' => 'Daily checkin not found'
            ], 404);
        }

        $validator = Validator::make($request->all(), [
            'child_id' => 'sometimes|exists:childrens,id',
            'date' => 'sometimes|date',
            'status' => 'sometimes|string|in:present,absent,latesick',
            'notes' => 'nullable|string',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'errors' => $validator->errors()
            ], 422);
        }

        $checkin->update($request->all());

        return response()->json([
            'success' => true,
            'data' => $checkin
        ]);
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy($id)
    {
        $checkin = DailyCheckin::find($id);

        if (!$checkin) {
            return response()->json([
                'success' => false,
                'message' => 'Daily checkin not found'
            ], 404);
        }

        $checkin->delete();

        return response()->json([
            'success' => true,
            'message' => 'Daily checkin deleted successfully'
        ]);
    }
}
