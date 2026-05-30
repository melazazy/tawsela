<?php

namespace Database\Seeders;

use App\Models\Category;
use Illuminate\Database\Seeder;

class CategorySeeder extends Seeder
{
    public function run(): void
    {
        $categories = [
            ['name' => 'إلكترونيات', 'slug' => 'electronics', 'description' => 'Electronic devices and accessories'],
            ['name' => 'ملابس', 'slug' => 'clothing', 'description' => 'Clothing and fashion'],
            ['name' => 'أثاث', 'slug' => 'furniture', 'description' => 'Home furniture and decor'],
            ['name' => 'خدمات منزلية', 'slug' => 'home-services', 'description' => 'Home maintenance and cleaning services'],
            ['name' => 'خدمات تعليمية', 'slug' => 'educational-services', 'description' => 'Tutoring and educational services'],
            ['name' => 'صحة وجمال', 'slug' => 'health-beauty', 'description' => 'Health and beauty products'],
        ];

        foreach ($categories as $category) {
            Category::create($category);
        }
    }
}
