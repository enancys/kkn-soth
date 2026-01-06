<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class EducationalActivity extends Model
{
    use HasFactory;

    protected $fillable = [
        'child_id',
        'title',
        'description',
        'date',
        'location',
        'photo',
    ];

    // Relasi ke anak
    public function child()
    {
        return $this->belongsTo(Children::class, 'child_id');
    }
}
