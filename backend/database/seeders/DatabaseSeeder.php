<?php

namespace Database\Seeders;

use App\Models\User;
use App\Models\Category;
use App\Models\Item;
use App\Models\VendorWallet;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        $this->call(CategorySeeder::class);

        $vendor = User::create([
            'name' => 'متجر التجربة',
            'email' => 'vendor@demo.com',
            'password_hash' => Hash::make('password'),
            'phone' => '01000000001',
            'role' => 'vendor',
            'status' => 'active',
        ]);

        VendorWallet::create([
            'vendor_id' => $vendor->id,
            'balance' => 0,
            'pending_balance' => 0,
        ]);

        $customer = User::create([
            'name' => 'عميل تجريبي',
            'email' => 'customer@demo.com',
            'password_hash' => Hash::make('password'),
            'phone' => '01000000002',
            'role' => 'customer',
            'status' => 'active',
        ]);

        $admin = User::create([
            'name' => 'مسئول النظام',
            'email' => 'admin@demo.com',
            'password_hash' => Hash::make('password'),
            'phone' => '01000000003',
            'role' => 'admin',
            'status' => 'active',
        ]);

        $categories = Category::all();

        $items = [
            ['title' => 'سماعات بلوتوث', 'description' => 'سماعات لاسلكية عالية الجودة', 'price' => 250.00, 'item_type' => 'product', 'category_id' => $categories[0]->id],
            ['title' => 'شاحن متنقل', 'description' => 'باور بانك 10000mAh', 'price' => 180.00, 'item_type' => 'product', 'category_id' => $categories[0]->id],
            ['title' => 'قميص قطني', 'description' => 'قميص قطني مريح للاستخدام اليومي', 'price' => 120.00, 'item_type' => 'product', 'category_id' => $categories[1]->id],
            ['title' => 'كنبة 3 مقاعد', 'description' => 'كنبة مودرن مريحة', 'price' => 3500.00, 'item_type' => 'product', 'category_id' => $categories[2]->id],
            ['title' => 'خدمة تنظيف منزل', 'description' => 'تنظيف شامل للشقة', 'price' => 300.00, 'item_type' => 'service', 'category_id' => $categories[3]->id],
            ['title' => 'خدمة سباكة', 'description' => 'إصلاح وصيانة سباكة', 'price' => 200.00, 'item_type' => 'service', 'category_id' => $categories[3]->id],
            ['title' => 'دروس خصوصية رياضيات', 'description' => 'مدرس رياضيات للمرحلة الثانوية', 'price' => 150.00, 'item_type' => 'service', 'category_id' => $categories[4]->id],
        ];

        foreach ($items as $itemData) {
            Item::create(array_merge($itemData, [
                'vendor_id' => $vendor->id,
                'is_available' => true,
                'currency' => 'EGP',
            ]));
        }
    }
}
