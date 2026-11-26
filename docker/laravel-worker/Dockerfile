# syntax=docker/dockerfile:1.7

FROM composer:2.8.4 AS vendor
WORKDIR /app
COPY backend/composer.json backend/composer.lock ./
RUN composer install --no-dev --no-scripts --no-autoloader --prefer-dist --no-interaction
COPY backend/ .
RUN composer dump-autoload --optimize --no-dev --classmap-authoritative

FROM php:8.2.27-cli-alpine AS production

LABEL org.opencontainers.image.title="abos-laravel-worker" \
      org.opencontainers.image.description="ABOS Laravel Queue & Horizon Worker" \
      org.opencontainers.image.vendor="Bitspark ABOS"

RUN apk add --no-cache \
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
      pcntl \
      zip \
    && apk add --no-cache --virtual .build-deps $PHPIZE_DEPS \
    && pecl install redis \
    && docker-php-ext-enable redis \
    && apk del .build-deps \
    && rm -rf /var/cache/apk/* /tmp/pear

WORKDIR /var/www/html
COPY --from=vendor --chown=www-data:www-data /app /var/www/html
RUN chown -R www-data:www-data /var/www/html/storage /var/www/html/bootstrap/cache

USER www-data
STOPSIGNAL SIGTERM

CMD ["php", "artisan", "queue:work", "redis", "--queue=critical,integrations,notifications,ai,analytics,default", "--sleep=3", "--tries=3", "--max-time=3600"]
