<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class AddressResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'label' => $this->label,
            'governorate' => $this->governorate,
            'city' => $this->city,
            'district' => $this->district,
            'street' => $this->street,
            'building' => $this->building,
            'apartment' => $this->apartment,
            'phone' => $this->phone,
            'notes' => $this->notes,
            'is_default' => $this->is_default,
        ];
    }
}
