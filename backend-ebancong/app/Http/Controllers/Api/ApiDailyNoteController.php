<?php
namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\DailyNote;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class ApiDailyNoteController extends Controller
{
public function index($childId)
{
    $notes = DailyNote::where('child_id', $childId)
        ->orderBy('date', 'desc')
        ->get();

    return response()->json([
        'success' => true,
        'data' => $notes
    ]);
}


    public function store(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'child_id' => 'required|exists:childrens,id',
            'date' => 'required|date',
            'mood' => 'nullable|string|max:50',
            'notes' => 'nullable|string',
            'photo' => 'nullable|image|max:2048',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'errors' => $validator->errors(),
            ], 422);
        }

        $data = $request->all();

        if ($request->hasFile('photo')) {
            $data['photo'] = $request->file('photo')->store('daily_notes', 'public');
        }

        $note = DailyNote::create($data);

        return response()->json([
            'success' => true,
            'data' => $note,
        ], 201);
    }

    public function update(Request $request, $id)
    {
        $note = DailyNote::find($id);

        if (!$note) {
            return response()->json([
                'success' => false,
                'message' => 'Note not found',
            ], 404);
        }

        $validator = Validator::make($request->all(), [
            'date' => 'sometimes|date',
            'mood' => 'nullable|string|max:50',
            'notes' => 'nullable|string',
            'photo' => 'nullable|image|max:2048',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'errors' => $validator->errors(),
            ], 422);
        }

        $data = $request->all();

        if ($request->hasFile('photo')) {
            $data['photo'] = $request->file('photo')->store('daily_notes', 'public');
        }

        $note->update($data);

        return response()->json([
            'success' => true,
            'data' => $note
        ]);
    }

    public function destroy($id)
    {
        $note = DailyNote::find($id);

        if (!$note) {
            return response()->json([
                'success' => false,
                'message' => 'Note not found',
            ], 404);
        }

        $note->delete();

        return response()->json([
            'success' => true,
            'message' => 'Daily note deleted'
        ]);
    }
}
