<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration {
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::table('educational_activities', function (Blueprint $table) {
            $table->foreignId('child_id')
                ->nullable() // jika ada kegiatan yang belum ada anak
                ->after('id')
                ->constrained('childrens')
                ->onDelete('cascade');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::table('educational_activities', function (Blueprint $table) {
            //
        });
    }
};
