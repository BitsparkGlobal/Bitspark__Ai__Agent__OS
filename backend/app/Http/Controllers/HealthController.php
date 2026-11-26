<?php

namespace App\Http\Controllers;

use Illuminate\Http\JsonResponse;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Throwable;

class HealthController extends Controller
{
    /**
     * Liveness probe: verifies PHP-FPM and Laravel application boot are alive.
     */
    public function live(): JsonResponse
    {
        return response()->json([
            'status' => 'ok',
            'service' => 'laravel-api',
        ], 200);
    }

    /**
     * Readiness probe: verifies critical dependencies (Database and Cache/Redis)
     * without exposing internal credentials, hostnames, or stack traces.
     */
    public function ready(): JsonResponse
    {
        $checks = [
            'database' => 'ok',
            'cache' => 'ok',
        ];
        $healthy = true;

        try {
            DB::connection()->getPdo();
            DB::connection()->select('SELECT 1');
        } catch (Throwable) {
            $checks['database'] = 'unavailable';
            $healthy = false;
        }

        try {
            Cache::store()->get('abos_health_probe');
        } catch (Throwable) {
            $checks['cache'] = 'unavailable';
            $healthy = false;
        }

        return response()->json([
            'status' => $healthy ? 'ready' : 'degraded',
            'service' => 'laravel-api',
            'checks' => $checks,
        ], $healthy ? 200 : 503);
    }
}
