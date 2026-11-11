<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        // MySQL can leave the table behind if adding the foreign key fails.
        if (Schema::hasTable('tasks')) {
            foreach (Schema::getForeignKeys('tasks') as $foreignKey) {
                if ($foreignKey['columns'] === ['project_id']
                    && $foreignKey['foreign_table'] === 'projects'
                    && $foreignKey['foreign_columns'] === ['id']
                    && $foreignKey['on_delete'] === 'cascade') {
                    return;
                }
            }

            Schema::table('tasks', function (Blueprint $table) {
                $table->foreign('project_id')->references('id')->on('projects')->cascadeOnDelete();
            });

            return;
        }

        Schema::create('tasks', function (Blueprint $table) {
            $table->id();
            $table->foreignId('project_id')->constrained()->cascadeOnDelete();
            $table->string('title');
            $table->text('description')->nullable();
            $table->string('status')->default('new');
            $table->string('priority')->default('medium');
            $table->date('due_date')->nullable();
            $table->timestamp('completed_at')->nullable();
            $table->unsignedInteger('position')->default(0);
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('tasks');
    }
};
