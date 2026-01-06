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
        Schema::create('materials', function (Blueprint $table) {
            $table->id();
            $table->string('title'); // Judul materi
            $table->text('description')->nullable(); // Deskripsi singkat
            $table->longText('content')->nullable(); // Konten utama, bisa HTML/Markdown
            $table->string('image')->nullable(); // Path atau URL gambar
            $table->string('author')->nullable(); // Optional: penulis materi
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('materials');
    }
};
