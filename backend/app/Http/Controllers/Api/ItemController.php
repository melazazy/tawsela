<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\StoreItemRequest;
use App\Http\Resources\ItemResource;
use App\Models\Item;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Spatie\MediaLibrary\MediaCollections\Models\Media;

class ItemController extends Controller
{
    public function index(Request $request): JsonResponse
    {
        $query = Item::with(['vendor', 'category'])
            ->available();

        if ($request->filled('category_id')) {
            $query->where('category_id', $request->category_id);
        }

        if ($request->filled('item_type')) {
            $query->where('item_type', $request->item_type);
        }

        if ($request->filled('search')) {
            $search = $request->search;
            $query->where(function ($q) use ($search) {
                $q->where('title', 'like', "%{$search}%")
                  ->orWhere('description', 'like', "%{$search}%");
            });
        }

        if ($request->filled('vendor_id')) {
            $query->where('vendor_id', $request->vendor_id);
        }

        $sortField = $request->sort_by ?? 'created_at';
        $sortOrder = $request->sort_order ?? 'desc';
        $allowedSorts = ['price', 'created_at', 'title'];

        if (in_array($sortField, $allowedSorts)) {
            $query->orderBy($sortField, $sortOrder === 'asc' ? 'asc' : 'desc');
        }

        $items = $request->filled('all') ? $query->get() : $query->paginate($request->per_page ?? 20);

        return response()->json([
            'data' => ItemResource::collection($items),
        ]);
    }

    public function store(StoreItemRequest $request): JsonResponse
    {
        $item = Item::create([
            'vendor_id' => $request->user()->id,
            'category_id' => $request->category_id,
            'title' => $request->title,
            'description' => $request->description,
            'price' => $request->price,
            'currency' => 'EGP',
            'item_type' => $request->item_type,
            'is_available' => $request->boolean('is_available', true),
        ]);

        if ($request->hasFile('image')) {
            $item->addMediaFromRequest('image')
                ->toMediaCollection('item-images');
            $item->update([
                'image_url' => $item->getFirstMediaUrl('item-images'),
            ]);
        }

        return response()->json([
            'data' => new ItemResource($item->load(['vendor', 'category'])),
        ], 201);
    }

    public function show(Item $item): JsonResponse
    {
        if (!$item->is_available) {
            return response()->json([
                'message' => 'هذا المنتج غير متاح حالياً',
            ], 404);
        }

        return response()->json([
            'data' => new ItemResource($item->load(['vendor', 'category'])),
        ]);
    }
}
