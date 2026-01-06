<?php
namespace App\Http\Controllers\Api;

use App\Models\News;
use Illuminate\Http\Request;
use App\Http\Controllers\Controller;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;
use Illuminate\Validation\Rule;

class ApiNewsController extends Controller
{
    /**
     * Get all news with filters
     */
    public function index(Request $request)
    {
        try {
            $query = News::query();

            // Filter category
            if ($request->category) {
                $validCategories = ['artikel', 'video', 'materi', 'kegiatan'];
                if (in_array(strtolower($request->category), $validCategories)) {
                    $query->where('category', $request->category);
                }
            }

            // Filter subcategory
            if ($request->sub_category) {
                $validSubCategories = ['kesehatan', 'mpasi', 'pendidikan', 'semua'];
                if (in_array(strtolower($request->sub_category), $validSubCategories)) {
                    $query->where('sub_category', $request->sub_category);
                }
            }

            // Search
            if ($request->search) {
                $query->where(function ($q) use ($request) {
                    $q->where('title', 'like', '%' . $request->search . '%')
                        ->orWhere('excerpt', 'like', '%' . $request->search . '%')
                        ->orWhere('contents', 'like', '%' . $request->search . '%');
                });
            }

            // Pagination (opsional, tapi recommended)
            $perPage = $request->per_page ?? 20;
            $news = $query->orderBy('created_at', 'desc')
                ->paginate($perPage);

            return response()->json([
                'status' => true,
                'message' => 'Data berita berhasil diambil',
                'data' => $news->items(),
                'meta' => [
                    'total' => $news->total(),
                    'per_page' => $news->perPage(),
                    'current_page' => $news->currentPage(),
                    'last_page' => $news->lastPage(),
                ]
            ]);

        } catch (\Exception $e) {
            Log::error('Error fetching news: ' . $e->getMessage());

            return response()->json([
                'status' => false,
                'message' => 'Terjadi kesalahan server',
                'error' => config('app.debug') ? $e->getMessage() : null
            ], 500);
        }
    }

    /**
     * Show single news detail
     */
    public function show($slug)
    {
        try {
            $news = News::where('slug', $slug)->firstOrFail();

            // Tambah views
            $news->increment('views');

            return response()->json([
                'status' => true,
                'message' => 'Detail berita berhasil diambil',
                'data' => $news
            ]);

        } catch (\Illuminate\Database\Eloquent\ModelNotFoundException $e) {
            return response()->json([
                'status' => false,
                'message' => 'Berita tidak ditemukan'
            ], 404);

        } catch (\Exception $e) {
            Log::error('Error fetching news detail: ' . $e->getMessage());

            return response()->json([
                'status' => false,
                'message' => 'Terjadi kesalahan server'
            ], 500);
        }
    }

    /**
     * Store new news
     */
    public function store(Request $request)
    {
        try {
            $validated = $request->validate([
                'title' => 'required|string|min:3|max:255',
                'category' => [
                    'required',
                    Rule::in(['artikel', 'video', 'materi', 'kegiatan'])
                ],
                'sub_category' => [
                    'required',
                    Rule::in(['kesehatan', 'mpasi', 'pendidikan', 'semua'])
                ],
                'contents' => 'required|string|min:10',
                'author' => 'nullable|string|max:100',
                'excerpt' => 'nullable|string|max:200',
                'is_new' => 'nullable|boolean',
                'thumbnail' => 'nullable|image|mimes:jpg,jpeg,png,gif,webp|max:2048', // 2MB max
            ]);

            // === Upload thumbnail jika ada ===
            $thumbnailPath = null;

            if ($request->hasFile('thumbnail')) {
                $file = $request->file('thumbnail');

                // Generate unique filename
                $filename = Str::random(40) . '.' . $file->getClientOriginalExtension();

                // Store file
                $path = $file->storeAs('news_media', $filename, 'public');
                $thumbnailPath = $path; // Simpan PATH RELATIF saja

                Log::info('Thumbnail uploaded:', [
                    'original_name' => $file->getClientOriginalName(),
                    'stored_path' => $path,
                    'size' => $file->getSize()
                ]);
            }

            // Generate slug (dengan handling duplicate)
            $baseSlug = Str::slug($validated['title']);
            $slug = $baseSlug;
            $counter = 1;

            while (News::where('slug', $slug)->exists()) {
                $slug = $baseSlug . '-' . $counter;
                $counter++;
            }

            // Create news
            $news = News::create([
                'title' => $validated['title'],
                'slug' => $slug,
                'category' => $validated['category'],
                'sub_category' => $validated['sub_category'],
                'author' => $validated['author'] ?? 'Admin',
                'excerpt' => $validated['excerpt'] ?? Str::limit($validated['contents'], 120),
                'contents' => $validated['contents'],
                'thumbnail' => $thumbnailPath, // SIMPAN PATH RELATIF
                'is_new' => $validated['is_new'] ?? false,
            ]);

            Log::info('News created:', ['id' => $news->id, 'title' => $news->title]);

            return response()->json([
                'status' => true,
                'message' => 'Berita berhasil dibuat',
                'data' => $news
            ], 201);

        } catch (\Illuminate\Validation\ValidationException $e) {
            return response()->json([
                'status' => false,
                'message' => 'Validasi gagal',
                'errors' => $e->errors()
            ], 422);

        } catch (\Exception $e) {
            Log::error('Error creating news: ' . $e->getMessage());

            return response()->json([
                'status' => false,
                'message' => 'Gagal membuat berita'
            ], 500);
        }
    }

    /**
     * Update existing news
     */
    public function update(Request $request, $id)
    {
        try {
            $news = News::findOrFail($id);

            $validated = $request->validate([
                'title' => 'sometimes|required|string|min:3|max:255',
                'category' => [
                    'sometimes',
                    'required',
                    Rule::in(['artikel', 'video', 'materi', 'kegiatan'])
                ],
                'sub_category' => [
                    'sometimes',
                    'required',
                    Rule::in(['kesehatan', 'mpasi', 'pendidikan', 'semua'])
                ],
                'contents' => 'sometimes|required|string|min:10',
                'author' => 'nullable|string|max:100',
                'excerpt' => 'nullable|string|max:200',
                'is_new' => 'nullable|boolean',
                'thumbnail' => 'nullable|image|mimes:jpg,jpeg,png,gif,webp|max:2048',
                'remove_thumbnail' => 'nullable|boolean', // Flag untuk hapus thumbnail
            ]);

            // Handle thumbnail removal
            if ($request->boolean('remove_thumbnail') && $news->thumbnail) {
                Storage::disk('public')->delete($news->thumbnail);
                $news->thumbnail = null;
            }

            // Handle new thumbnail upload
            if ($request->hasFile('thumbnail')) {
                // Hapus thumbnail lama jika ada
                if ($news->thumbnail) {
                    Storage::disk('public')->delete($news->thumbnail);
                }

                $file = $request->file('thumbnail');
                $filename = Str::random(40) . '.' . $file->getClientOriginalExtension();
                $path = $file->storeAs('news_media', $filename, 'public');

                $validated['thumbnail'] = $path;
            }

            // Update slug jika title berubah
            if ($request->has('title') && $request->title !== $news->title) {
                $baseSlug = Str::slug($validated['title']);
                $slug = $baseSlug;
                $counter = 1;

                while (News::where('slug', $slug)->where('id', '!=', $news->id)->exists()) {
                    $slug = $baseSlug . '-' . $counter;
                    $counter++;
                }

                $validated['slug'] = $slug;
            }

            // Update news
            $news->update($validated);

            Log::info('News updated:', ['id' => $news->id]);

            return response()->json([
                'status' => true,
                'message' => 'Berita berhasil diperbarui',
                'data' => $news
            ]);

        } catch (\Illuminate\Database\Eloquent\ModelNotFoundException $e) {
            return response()->json([
                'status' => false,
                'message' => 'Berita tidak ditemukan'
            ], 404);

        } catch (\Illuminate\Validation\ValidationException $e) {
            return response()->json([
                'status' => false,
                'message' => 'Validasi gagal',
                'errors' => $e->errors()
            ], 422);

        } catch (\Exception $e) {
            Log::error('Error updating news: ' . $e->getMessage());

            return response()->json([
                'status' => false,
                'message' => 'Gagal memperbarui berita'
            ], 500);
        }
    }

    /**
     * Delete news
     */
    public function destroy($id)
    {
        try {
            $news = News::findOrFail($id);

            // Hapus thumbnail jika ada
            if ($news->thumbnail) {
                Storage::disk('public')->delete($news->thumbnail);
            }

            $news->delete();

            Log::info('News deleted:', ['id' => $id]);

            return response()->json([
                'status' => true,
                'message' => 'Berita berhasil dihapus'
            ]);

        } catch (\Illuminate\Database\Eloquent\ModelNotFoundException $e) {
            return response()->json([
                'status' => false,
                'message' => 'Berita tidak ditemukan'
            ], 404);

        } catch (\Exception $e) {
            Log::error('Error deleting news: ' . $e->getMessage());

            return response()->json([
                'status' => false,
                'message' => 'Gagal menghapus berita'
            ], 500);
        }
    }

    /**
     * Upload media (for content editor)
     */
    public function uploadMedia(Request $request)
    {
        try {
            $validated = $request->validate([
                'media' => 'required|file|mimes:jpg,jpeg,png,gif,webp,mp4,mov,avi,mp3,pdf,doc,docx|max:10240', // 10MB max
            ]);

            $file = $request->file('media');
            $originalName = pathinfo($file->getClientOriginalName(), PATHINFO_FILENAME);
            $extension = $file->getClientOriginalExtension();

            // Generate safe filename
            $filename = Str::slug($originalName) . '-' . Str::random(8) . '.' . $extension;

            // Store in specific folder based on type
            $type = $file->getMimeType();
            $folder = 'news_media';

            if (str_starts_with($type, 'image/')) {
                $folder = 'news_media/images';
            } elseif (str_starts_with($type, 'video/')) {
                $folder = 'news_media/videos';
            } elseif (str_starts_with($type, 'audio/')) {
                $folder = 'news_media/audio';
            } else {
                $folder = 'news_media/files';
            }

            $path = $file->storeAs($folder, $filename, 'public');

            Log::info('Media uploaded:', [
                'type' => $type,
                'path' => $path,
                'size' => $file->getSize()
            ]);

            return response()->json([
                'url' => asset('storage/' . $path),
                'path' => $path
            ]);

        } catch (\Illuminate\Validation\ValidationException $e) {
            return response()->json([
                'error' => 'Validasi gagal',
                'errors' => $e->errors()
            ], 422);

        } catch (\Exception $e) {
            Log::error('Error uploading media: ' . $e->getMessage());

            return response()->json([
                'error' => 'Upload gagal'
            ], 500);
        }
    }

    /**
     * Get categories (helper endpoint for Flutter)
     */
    public function getCategories()
    {
        return response()->json([
            'status' => true,
            'data' => [
                'categories' => ['artikel', 'video', 'materi', 'kegiatan'],
                'sub_categories' => ['kesehatan', 'mpasi', 'pendidikan', 'semua']
            ]
        ]);
    }
}