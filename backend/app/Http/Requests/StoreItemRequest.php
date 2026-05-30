<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class StoreItemRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user()?->isVendor() && $this->user()?->isActive();
    }

    public function rules(): array
    {
        return [
            'category_id' => ['nullable', 'exists:categories,id'],
            'title' => ['required', 'string', 'max:255'],
            'description' => ['nullable', 'string', 'max:2000'],
            'price' => ['required', 'numeric', 'min:0.01'],
            'item_type' => ['required', 'string', 'in:product,service'],
            'image' => ['nullable', 'image', 'max:2048'],
            'is_available' => ['boolean'],
        ];
    }

    public function messages(): array
    {
        return [
            'title.required' => 'عنوان المنتج مطلوب',
            'price.required' => 'السعر مطلوب',
            'price.min' => 'السعر يجب أن يكون أكبر من صفر',
            'item_type.required' => 'نوع العنصر مطلوب',
            'item_type.in' => 'نوع العنصر يجب أن يكون منتج أو خدمة',
            'image.image' => 'الملف يجب أن يكون صورة',
            'image.max' => 'حجم الصورة يجب أن لا يتجاوز 2 ميجابايت',
        ];
    }
}
