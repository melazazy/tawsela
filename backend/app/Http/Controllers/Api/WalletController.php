<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\WalletResource;
use App\Models\VendorWallet;
use Illuminate\Http\JsonResponse;

class WalletController extends Controller
{
    public function index(): JsonResponse
    {
        $wallet = VendorWallet::where('vendor_id', request()->user()->id)->first();

        if (!$wallet) {
            return response()->json([
                'message' => 'المحفظة غير موجودة',
            ], 404);
        }

        return response()->json([
            'data' => new WalletResource($wallet),
        ]);
    }
}
