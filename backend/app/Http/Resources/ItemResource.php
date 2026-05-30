<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class ItemResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'vendor_id' => $this->vendor_id,
            'vendor_name' => $this->vendor?->name,
            'category_id' => $this->category_id,
            'category_name' => $this->category?->name,
            'title' => $this->title,
            'description' => $this->description,
            'price' => (float) $this->price,
            'currency' => $this->currency,
            'item_type' => $this->item_type,
            'image_url' => $this->image_url ? url('storage/' . $this->image_url) : null,
            'is_available' => $this->is_available,
            'created_at' => $this->created_at,
        ];
    }
}
