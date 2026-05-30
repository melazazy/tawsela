<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class StoreOrderRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'vendor_id' => ['required', 'exists:users,id'],
            'items' => ['required', 'array', 'min:1'],
            'items.*.item_id' => ['required', 'exists:items,id'],
            'items.*.quantity' => ['required', 'integer', 'min:1'],
            'shipping_address_id' => ['nullable', 'exists:addresses,id'],
            'booking_date' => ['nullable', 'date', 'after:now'],
        ];
    }

    public function messages(): array
    {
        return [
            'items.required' => 'يجب إضافة منتج واحد على الأقل',
            'items.*.item_id.required' => 'معرف المنتج مطلوب',
            'items.*.quantity.min' => 'الكمية يجب أن تكون 1 على الأقل',
            'shipping_address_id.exists' => 'عنوان الشحن غير صحيح',
            'booking_date.after' => 'تاريخ الحجز يجب أن يكون في المستقبل',
        ];
    }

    protected function withValidator($validator): void
    {
        $validator->after(function ($validator) {
            $items = $this->input('items', []);
            $vendorId = $this->input('vendor_id');

            foreach ($items as $index => $itemData) {
                $item = \App\Models\Item::find($itemData['item_id'] ?? null);

                if (!$item) {
                    $validator->errors()->add(
                        "items.{$index}.item_id",
                        'المنتج غير موجود'
                    );
                    continue;
                }

                if ((int) $item->vendor_id !== (int) $vendorId) {
                    $validator->errors()->add(
                        "items.{$index}.item_id",
                        'المنتج لا ينتمي لهذا التاجر'
                    );
                }

                if (!$item->is_available) {
                    $validator->errors()->add(
                        "items.{$index}.item_id",
                        'المنتج غير متاح حالياً'
                    );
                }

                if ($item->item_type === 'service' && !$this->input('booking_date')) {
                    $validator->errors()->add(
                        'booking_date',
                        'تاريخ الحجز مطلوب للخدمات'
                    );
                }
            }
        });
    }
}
