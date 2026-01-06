<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use App\Models\EducationalActivity;

class Children extends Model
{
    use HasFactory;

    protected $table = 'childrens';

    protected $fillable = ['parent_id', 'name', 'age', 'class', 'profile_picture'];

    // Relasi ke Parent
    public function parent()
    {
        return $this->belongsTo(Parents::class);
    }

    // Dalam App\Models\Child.php

    public function tasks()
    {
        return $this->hasMany(Task::class, 'child_id');
    }

    public function dailyCheckins()
    {
        return $this->hasMany(DailyCheckin::class, 'child_id');
    }

    public function dailyNotes()
    {
        return $this->hasMany(DailyNote::class, 'child_id');
    }

    public function educationalActivities()
    {
        return $this->hasMany(EducationalActivity::class, 'child_id');
    }

    public function growthRecords()
    {
        return $this->hasMany(GrowthRecord::class, 'child_id');
    }
}
