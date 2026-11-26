<?php

namespace Tests\Feature;

use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use RuntimeException;
use Tests\TestCase;

class HealthCheckTest extends TestCase
{
    public function test_liveness_endpoint_returns_ok(): void
    {
        $response = $this->getJson('/api/health/live');

        $response->assertStatus(200)
            ->assertJson([
                'status' => 'ok',
                'service' => 'laravel-api',
            ]);
    }

    public function test_readiness_endpoint_returns_ready_when_dependencies_are_up(): void
    {
        $response = $this->getJson('/api/health/ready');

        $response->assertStatus(200)
            ->assertJson([
                'status' => 'ready',
                'service' => 'laravel-api',
                'checks' => [
                    'database' => 'ok',
                    'cache' => 'ok',
                ],
            ]);
    }

    public function test_readiness_endpoint_returns_503_when_database_is_unavailable(): void
    {
        DB::shouldReceive('connection')
            ->once()
            ->andThrow(new RuntimeException('Simulated DB connection failure with secret=xyz'));

        Cache::shouldReceive('store->get')
            ->once()
            ->with('abos_health_probe')
            ->andReturn(null);

        $response = $this->getJson('/api/health/ready');

        $response->assertStatus(503)
            ->assertJson([
                'status' => 'degraded',
                'checks' => [
                    'database' => 'unavailable',
                    'cache' => 'ok',
                ],
            ]);

        $this->assertStringNotContainsString('secret=xyz', $response->getContent());
    }
}
