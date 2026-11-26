# syntax=docker/dockerfile:1.7

FROM composer:2.8.4 AS vendor
WORKDIR /app
COPY backend/composer.json backend/composer.lock ./
RUN composer install --no-dev --no-scripts --no-autoloader --prefer-dist --no-interaction
COPY backend/ .
RUN composer dump-autoload --optimize --no-dev --classmap-authoritative

FROM node:22.14.0-alpine AS assets
WORKDIR /app
COPY backend/package.json ./
RUN npm install --no-audit --no-fund
COPY backend/vite.config.js ./
COPY backend/resources ./resources
RUN npm run build

FROM php:8.2.27-fpm-alpine AS production

LABEL org.opencontainers.image.title="abos-laravel-api" \
      org.opencontainers.image.description="ABOS Laravel Business API (PHP-FPM + Nginx)" \
      org.opencontainers.image.vendor="Bitspark ABOS"

RUN apk add --no-cache \
      nginx \
      curl \
      libpq-dev \
      icu-dev \
      libzip-dev \
      oniguruma-dev \
      linux-headers \
    && docker-php-ext-install -j$(nproc) \
      pdo_pgsql \
      pgsql \
      bcmath \
      intl \
      opcache \
      pcntl \
      zip \
    && apk add --no-cache --virtual .build-deps $PHPIZE_DEPS \
    && pecl install redis \
    && docker-php-ext-enable redis \
    && apk del .build-deps \
    && rm -rf /var/cache/apk/* /tmp/pear

RUN { \
      echo "opcache.enable=1"; \
      echo "opcache.memory_consumption=256"; \
      echo "opcache.interned_strings_buffer=16"; \
      echo "opcache.max_accelerated_files=20000"; \
      echo "opcache.validate_timestamps=0"; \
      echo "expose_php=Off"; \
    } > /usr/local/etc/php/conf.d/zz-production.ini

WORKDIR /var/www/html

COPY --from=vendor --chown=www-data:www-data /app /var/www/html
COPY --from=assets --chown=www-data:www-data /app/public/build /var/www/html/public/build
COPY docker/laravel-api/nginx.conf /etc/nginx/http.d/default.conf
COPY docker/laravel-api/entrypoint.sh /usr/local/bin/entrypoint.sh

RUN chmod +x /usr/local/bin/entrypoint.sh \
    && mkdir -p /var/lib/nginx/tmp /var/log/nginx /run/nginx \
    && chown -R www-data:www-data /var/www/html/storage /var/www/html/bootstrap/cache /var/lib/nginx /var/log/nginx /run/nginx

USER www-data

EXPOSE 8080
STOPSIGNAL SIGTERM

HEALTHCHECK --interval=15s --timeout=5s --start-period=30s --retries=3 \
  CMD curl -fsS http://127.0.0.1:8080/api/health/live || exit 1

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
