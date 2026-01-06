<?php
namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Casts\Attribute;

class News extends Model
{
    protected $fillable = [
        'title',
        'slug',
        'category',
        'sub_category',
        'author',
        'excerpt',
        'contents',
        'thumbnail',
        'views',
        'is_new',
    ];

    protected $casts = [
        'is_new' => 'boolean',
        'views' => 'integer',
    ];

    protected $appends = ['thumbnail_url', 'created_at_formatted'];

    /**
     * Get thumbnail URL
     */
    protected function thumbnailUrl(): Attribute
    {
        return Attribute::make(
            get: function () {
                if (!$this->thumbnail) {
                    return $this->getFallbackImage();
                }

                // Generate full URL
                $baseUrl = rtrim(config('app.url'), '/');
                $cleanPath = ltrim($this->thumbnail, '/');

                return $baseUrl . '/storage/' . $cleanPath;
            }
        );
    }

    /**
     * Get formatted created_at
     */
    protected function createdAtFormatted(): Attribute
    {
        return Attribute::make(
            get: fn() => $this->created_at?->format('d M Y, H:i') ?? ''
        );
    }

    /**
     * Fallback image
     */
    protected function getFallbackImage(): string
    {
        $fallbacks = [
            'artikel' => 'https://images.unsplash.com/photo-1585829365295-ab7cd400c167?w=400&h=300&fit=crop',
            'video' => 'https://images.unsplash.com/photo-1593359677879-a4bb92f829d1?w=400&h=300&fit=crop',
            'materi' => 'https://images.unsplash.com/photo-1501504905252-473c47e087f8?w=400&h=300&fit=crop',
            'kegiatan' => 'https://images.unsplash.com/photo-1542744173-8e7e53415bb0?w=400&h=300&fit=crop',
        ];

        return $fallbacks[strtolower($this->category)]
            ?? 'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=400&h=300&fit=crop';
    }

    /**
     * Scope for active news
     */
    public function scopeActive($query)
    {
        return $query->where('is_active', true); // tambah field is_active jika perlu
    }

    /**
     * Scope for popular news
     */
    public function scopePopular($query, $limit = 5)
    {
        return $query->orderBy('views', 'desc')->limit($limit);
    }

    /**
     * Scope for new news
     */
    public function scopeNew($query)
    {
        return $query->where('is_new', true)
            ->orWhere('created_at', '>=', now()->subDays(7));
    }
}