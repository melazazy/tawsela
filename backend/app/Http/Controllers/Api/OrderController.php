<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\StoreOrderRequest;
use App\Http\Resources\OrderResource;
use App\Models\Item;
use App\Models\Order;
use App\Models\PaymentTransaction;
use App\Models\VendorWallet;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;

class OrderController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $user = $request->user();

        $query = Order::with(['items.item', 'vendor', 'customer', 'shippingAddress']);

        if ($user->isVendor()) {
            $query->where('vendor_id', $user->id);
        } else {
            $query->where('customer_id', $user->id);
        }

        if ($request->filled('status')) {
            $query->where('status', $request->status);
        }

        $orders = $query->orderBy('created_at', 'desc')->get();

        return response()->json([
            'data' => OrderResource::collection($orders),
        ]);
    }

    public function store(StoreOrderRequest $request): JsonResponse
    {
        $validated = $request->validated();
        $vendorId = $validated['vendor_id'];
        $itemsData = $validated['items'];

        $totalPrice = 0;
        $orderItems = [];

        foreach ($itemsData as $itemData) {
            $item = Item::findOrFail($itemData['item_id']);

            if (!$item->is_available) {
                return response()->json([
                    'message' => "المنتج '{$item->title}' غير متاح حالياً",
                ], 422);
            }

            $quantity = $itemData['quantity'];
            $unitPrice = $item->price;
            $totalPrice += $unitPrice * $quantity;

            $orderItems[] = [
                'item_id' => $item->id,
                'quantity' => $quantity,
                'unit_price' => $unitPrice,
            ];
        }

        if ($request->filled('booking_date')) {
            $hasBooking = Order::where('vendor_id', $vendorId)
                ->where('booking_date', $request->booking_date)
                ->whereIn('status', ['pending', 'paid', 'booked'])
                ->exists();

            if ($hasBooking) {
                return response()->json([
                    'message' => 'هذا الموعد محجوز بالفعل. يرجى اختيار موعد آخر.',
                ], 409);
            }
        }

        $order = DB::transaction(function () use ($request, $vendorId, $totalPrice, $orderItems) {
            $order = Order::create([
                'customer_id' => $request->user()->id,
                'vendor_id' => $vendorId,
                'shipping_address_id' => $request->shipping_address_id,
                'total_price' => $totalPrice,
                'currency' => 'EGP',
                'status' => 'pending',
                'booking_date' => $request->booking_date,
            ]);

            foreach ($orderItems as $itemData) {
                $order->items()->create($itemData);
            }

            return $order;
        });

        $order->load(['items.item', 'vendor', 'customer', 'shippingAddress']);

        return response()->json([
            'data' => new OrderResource($order),
            'payment_url' => $this->generatePaymobPaymentUrl($order),
        ], 201);
    }

    public function show(Order $order): JsonResponse
    {
        $user = request()->user();

        if ($order->customer_id !== $user->id && $order->vendor_id !== $user->id && !$user->isAdmin()) {
            return response()->json([
                'message' => 'لا يمكنك عرض هذا الطلب',
            ], 403);
        }

        return response()->json([
            'data' => new OrderResource($order->load(['items.item', 'vendor', 'customer', 'shippingAddress', 'paymentTransaction'])),
        ]);
    }

    public function complete(Order $order): JsonResponse
    {
        $user = request()->user();

        if ($order->customer_id !== $user->id) {
            return response()->json([
                'message' => 'لا يمكنك تأكيد استلام هذا الطلب',
            ], 403);
        }

        if ($order->status !== 'paid') {
            return response()->json([
                'message' => 'يجب دفع الطلب أولاً قبل تأكيد الاستلام',
            ], 422);
        }

        DB::transaction(function () use ($order) {
            $order->update(['status' => 'delivered']);

            $wallet = VendorWallet::where('vendor_id', $order->vendor_id)->first();
            if ($wallet) {
                $commission = $order->total_price * config('paymob.commission_rate', 0.10);
                $vendorAmount = $order->total_price - $commission;

                $wallet->decrement('pending_balance', $vendorAmount);
                $wallet->increment('balance', $vendorAmount);
            }
        });

        return response()->json([
            'data' => new OrderResource($order->load(['items.item', 'vendor', 'customer'])),
            'message' => 'تم تأكيد استلام الطلب بنجاح',
        ]);
    }

    public function paymobWebhook(Request $request): JsonResponse
    {
        $hmacSecret = config('paymob.hmac_secret');
        $receivedHmac = $request->header('hmac') ?? $request->input('hmac');

        $computedHmac = hash_hmac('sha512', $request->getContent(), $hmacSecret);

        if ($receivedHmac && $receivedHmac !== $computedHmac) {
            Log::warning('Paymob webhook HMAC mismatch', [
                'received' => $receivedHmac,
                'expected' => $computedHmac,
            ]);
            return response()->json(['message' => 'Invalid signature'], 400);
        }

        $payload = $request->all();
        $paymobTxnId = $payload['obj']['id'] ?? $payload['transaction_id'] ?? null;

        if (!$paymobTxnId) {
            Log::error('Paymob webhook missing transaction ID', ['payload' => $payload]);
            return response()->json(['message' => 'Missing transaction ID'], 422);
        }

        $existing = PaymentTransaction::where('paymob_transaction_id', $paymobTxnId)->first();
        if ($existing) {
            return response()->json(['message' => 'Duplicate webhook'], 200);
        }

        $orderId = $payload['obj']['order']['id'] ?? $payload['order_id'] ?? null;
        if (!$orderId) {
            Log::error('Paymob webhook missing order ID', ['payload' => $payload]);
            return response()->json(['message' => 'Missing order ID'], 422);
        }

        $order = Order::find($orderId);
        if (!$order) {
            Log::error('Paymob webhook order not found', ['order_id' => $orderId]);
            return response()->json(['message' => 'Order not found'], 404);
        }

        if ($payload['obj']['success'] ?? $payload['success'] ?? false) {
            DB::transaction(function () use ($order, $paymobTxnId, $payload) {
                $order->update(['status' => 'paid']);

                PaymentTransaction::create([
                    'order_id' => $order->id,
                    'paymob_transaction_id' => $paymobTxnId,
                    'amount' => $order->total_price,
                    'currency' => 'EGP',
                    'status' => 'completed',
                    'payload' => $payload,
                ]);

                $commission = $order->total_price * config('paymob.commission_rate', 0.10);
                $vendorAmount = $order->total_price - $commission;

                VendorWallet::updateOrCreate(
                    ['vendor_id' => $order->vendor_id],
                    ['pending_balance' => DB::raw("pending_balance + {$vendorAmount}")]
                );
            });

            Log::info('Paymob webhook processed successfully', [
                'order_id' => $order->id,
                'transaction_id' => $paymobTxnId,
            ]);
        }

        return response()->json(['message' => 'Webhook received'], 200);
    }

    private function generatePaymobPaymentUrl(Order $order): ?string
    {
        $iframeId = config('paymob.iframe_id');
        $integrationId = config('paymob.integration_id');

        if (!$iframeId || !$integrationId) {
            Log::warning('Paymob not configured — payment URL not generated');
            return null;
        }

        return "https://accept.paymob.com/api/acceptance/iframes/{$iframeId}?payment_token=PLACEHOLDER";
    }
}
