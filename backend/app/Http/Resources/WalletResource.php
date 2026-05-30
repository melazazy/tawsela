<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class WalletResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'vendor_id' => $this->vendor_id,
            'balance' => (float) $this->balance,
            'pending_balance' => (float) $this->pending_balance,
            'total_earned' => (float) ($this->balance + $this->pending_balance),
            'updated_at' => $this->updated_at,
        ];
    }
}
