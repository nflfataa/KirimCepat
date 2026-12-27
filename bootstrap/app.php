<?php

use Illuminate\Cookie\Middleware\EncryptCookies;
use Illuminate\Foundation\Application;
use Illuminate\Foundation\Configuration\Exceptions;
use Illuminate\Foundation\Configuration\Middleware;
use Illuminate\Http\Request;
use Illuminate\Session\Middleware\StartSession;

return Application::configure(basePath: dirname(__DIR__))
    ->withRouting(
        web: __DIR__.'/../routes/web.php',
        api: __DIR__.'/../routes/api.php',
        commands: __DIR__.'/../routes/console.php',
        health: '/up',
    )
    ->withMiddleware(function (Middleware $middleware): void {
        // Di Azure App Service TLS diakhiri oleh load balancer, sehingga request tiba
        // sebagai HTTP biasa. Percaya header X-Forwarded-* agar url()/asset()/@vite
        // menghasilkan https:// (tanpa ini CSS/JS terblokir sebagai mixed content).
        $middleware->trustProxies(at: '*');

        $middleware->redirectGuestsTo(fn () => route('kurir.masuk'));
        $middleware->redirectUsersTo(fn () => route('kurir.dashboard'));

        // API kurir memakai sesi web; autentikasi token belum termasuk MVP.
        $middleware->api(prepend: [
            EncryptCookies::class,
            StartSession::class,
        ]);
    })
    ->withExceptions(function (Exceptions $exceptions): void {
        $exceptions->shouldRenderJsonWhen(
            fn (Request $request) => $request->is('api/*') || $request->expectsJson(),
        );
    })->create();
