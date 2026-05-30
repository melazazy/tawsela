<?php

namespace App\Jobs;

use App\Models\Order;
use App\Models\PaymentTransaction;
use App\Models\VendorWallet;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Foundation\Bus\Dispatchable;
use Illuminate\Foundation\Queue\Queueable;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;

class ProcessPaymobWebhook implements ShouldQueue
{
    use Dispatchable, Queueable;

    public function __construct(
        public array $payload,
        public string $paymobTransactionId,
    ) {}

    public function handle(): void
    {
        $orderId = $this->payload['obj']['order']['id'] ?? $this->payload['order_id'] ?? null;

        if (!$orderId) {
            Log::error('ProcessPaymobWebhook: missing order ID', ['payload' => $this->payload]);
            return;
        }

        $existing = PaymentTransaction::where('paymob_transaction_id', $this->paymobTransactionId)->first();
        if ($existing) {
            Log::info('ProcessPaymobWebhook: duplicate transaction skipped', [
                'transaction_id' => $this->paymobTransactionId,
            ]);
            return;
        }

        $order = Order::find($orderId);
        if (!$order) {
            Log::error('ProcessPaymobWebhook: order not found', ['order_id' => $orderId]);
            return;
        }

        $isSuccess = $this->payload['obj']['success'] ?? $this->payload['success'] ?? false;
        if (!$isSuccess) {
            Log::info('ProcessPaymobWebhook: payment not successful', [
                'order_id' => $orderId,
                'transaction_id' => $this->paymobTransactionId,
            ]);
            return;
        }

        DB::transaction(function () use ($order) {
            $order->update(['status' => 'paid']);

            PaymentTransaction::create([
                'order_id' => $order->id,
                'paymob_transaction_id' => $this->paymobTransactionId,
                'amount' => $order->total_price,
                'currency' => $order->currency,
                'status' => 'completed',
                'payload' => $this->payload,
            ]);

            $commission = $order->total_price * config('paymob.commission_rate', 0.10);
            $vendorAmount = $order->total_price - $commission;

            VendorWallet::updateOrCreate(
                ['vendor_id' => $order->vendor_id],
                ['pending_balance' => DB::raw("pending_balance + {$vendorAmount}")]
            );
        });

        Log::info('ProcessPaymobWebhook: completed successfully', [
            'order_id' => $order->id,
            'transaction_id' => $this->paymobTransactionId,
        ]);
    }
}
