<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\GrowthRecord;
use Illuminate\Support\Facades\Validator;

class ApiGrowthRecordController extends Controller
{
    // Tampilkan semua catatan pertumbuhan untuk anak tertentu
    public function index(Request $request)
    {
        $childId = $request->query('child_id');
        if (!$childId) {
            return response()->json(['success' => false, 'message' => 'child_id required'], 400);
        }

        $records = GrowthRecord::where('child_id', $childId)->get();
        return response()->json(['success' => true, 'data' => $records]);
    }


    // Tambah catatan pertumbuhan baru
    public function store(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'child_id' => 'required|exists:childrens,id',
            'date' => 'required|date',
            'weight' => 'nullable|numeric',
            'height' => 'nullable|numeric',
            'head_circumference' => 'nullable|numeric',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'errors' => $validator->errors()
            ], 422);
        }

        $record = GrowthRecord::create($request->all());

        return response()->json([
            'success' => true,
            'data' => $record
        ], 201);
    }

    // Tampilkan satu catatan
    public function show($id)
    {
        $record = GrowthRecord::find($id);

        if (!$record) {
            return response()->json([
                'success' => false,
                'message' => 'Record not found'
            ], 404);
        }

        return response()->json([
            'success' => true,
            'data' => $record
        ]);
    }

    // Update catatan
    public function update(Request $request, $id)
    {
        $record = GrowthRecord::find($id);

        if (!$record) {
            return response()->json([
                'success' => false,
                'message' => 'Record not found'
            ], 404);
        }

        $validator = Validator::make($request->all(), [
            'date' => 'nullable|date',
            'weight' => 'nullable|numeric',
            'height' => 'nullable|numeric',
            'head_circumference' => 'nullable|numeric',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'errors' => $validator->errors()
            ], 422);
        }

        $record->update($request->all());

        return response()->json([
            'success' => true,
            'data' => $record
        ]);
    }

    // Hapus catatan
    public function destroy($id)
    {
        $record = GrowthRecord::find($id);

        if (!$record) {
            return response()->json([
                'success' => false,
                'message' => 'Record not found'
            ], 404);
        }

        $record->delete();

        return response()->json([
            'success' => true,
            'message' => 'Record deleted successfully'
        ]);
    }
}
