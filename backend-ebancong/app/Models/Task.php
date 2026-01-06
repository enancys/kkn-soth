<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Task extends Model
{
    use HasFactory;

    protected $table = 'tasks';

    protected $fillable = [
        'child_id',
        'title',
        'description',
        'type',
        'deadline',
        'is_completed',
        'completion_date'
    ];

    public function child()
    {
        return $this->belongsTo(Children::class);
    }
}
