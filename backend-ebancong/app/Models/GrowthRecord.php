<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class GrowthRecord extends Model


{

    protected $table = 'growth_records';
    protected $fillable = [
        'child_id',
        'date',
        'weight',
        'height',
        'head_circumference',
        'notes'
    ];

    public function child()
    {
        return $this->belongsTo(Children::class);
    }
}