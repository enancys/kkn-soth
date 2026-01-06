<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class DailyNote extends Model
{
    protected $fillable = [
        'child_id',
        'date',
        'mood',
        'notes',
        'photo'
    ];

    public function child()
    {
        return $this->belongsTo(Children::class, 'child_id');
    }
}
