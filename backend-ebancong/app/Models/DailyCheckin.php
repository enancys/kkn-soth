<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class DailyCheckin extends Model
{
    use HasFactory;

    protected $table = 'daily_checkins';

    protected $fillable = ['child_id', 'date', 'status', 'notes'];

    public function child()
    {
        return $this->belongsTo(Children::class);
    }
}
