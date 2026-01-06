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
        Schema::create('daily_notes', function (Blueprint $table) {
            $table->id();
            Schema::create('daily_notes', function (Blueprint $table) {
                $table->id();
                $table->foreignId('child_id')->constrained('childrens')->onDelete('cascade');
                $table->date('date');
                $table->string('mood')->nullable();          // Senang, sedih, marah, dll
                $table->text('notes')->nullable();           // Isi catatanChildren harian
                $table->string('photo')->nullable();         // Optional foto aktivitas
                $table->timestamps();
            });

            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('daily_notes');
    }
};
