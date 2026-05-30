<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class IsVendor
{
    public function handle(Request $request, Closure $next): Response
    {
        $user = $request->user();

        if (!$user || !$user->isVendor()) {
            return response()->json([
                'message' => 'هذه الميزة متاحة للتجار فقط',
            ], 403);
        }

        if (!$user->isActive()) {
            return response()->json([
                'message' => 'حساب التاجر غير نشط بعد. يرجى الانتظار حتى يتم تفعيله.',
            ], 403);
        }

        return $next($request);
    }
}
