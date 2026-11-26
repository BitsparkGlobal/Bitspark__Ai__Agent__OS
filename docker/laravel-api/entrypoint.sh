#!/bin/sh
set -eu

if [ "$#" -gt 0 ]; then
  exec "$@"
fi

# Cache configuration, routes, and views using runtime environment variables
php artisan config:cache --no-interaction
php artisan route:cache --no-interaction
php artisan view:cache --no-interaction

php-fpm -D
exec nginx -g "daemon off;"
