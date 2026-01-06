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
        Schema::create('events', function (Blueprint $table) {
            $table->id();
            $table->string('title'); // Judul acara
            $table->text('description')->nullable(); // Deskripsi acara
            $table->string('location')->nullable(); // Lokasi
            $table->date('date'); // Tanggal acara
            $table->time('start_time')->nullable(); // Waktu mulai
            $table->time('end_time')->nullable();   // Waktu selesai
            $table->string('image')->nullable(); // opsional: gambar acara
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('events');
    }
};
