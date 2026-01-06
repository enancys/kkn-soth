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
        Schema::create('news', function (Blueprint $table) {
            $table->id();
            $table->string('title');
            $table->string('slug')->unique();
            $table->string('category');        // Artikel, Video, Materi, Kegiatan
            $table->string('sub_category');    // Kesehatan, Mpasi, Pendidikan, dll
            $table->string('author')->nullable();
            $table->text('excerpt')->nullable();
            $table->longText('contents');       // konten berita
            $table->string('thumbnail')->nullable(); // path gambar
            $table->boolean('is_new')->default(false);
            $table->integer('views')->default(0);
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('news');
    }
};
