<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Item extends Model
{
    protected $fillable = [
        'vendor_id',
        'category_id',
        'title',
        'description',
        'price',
        'currency',
        'item_type',
        'image_url',
        'is_available',
    ];

    protected function casts(): array
    {
        return [
            'price' => 'decimal:2',
            'is_available' => 'boolean',
        ];
    }

    public function vendor()
    {
        return $this->belongsTo(User::class, 'vendor_id');
    }

    public function category()
    {
        return $this->belongsTo(Category::class);
    }

    public function scopeProducts($query)
    {
        return $query->where('item_type', 'product');
    }

    public function scopeServices($query)
    {
        return $query->where('item_type', 'service');
    }

    public function scopeAvailable($query)
    {
        return $query->where('is_available', true);
    }
}
