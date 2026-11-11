#!/bin/sh
set -eu
cd /var/www/html
mkdir -p storage/app/private storage/app/public storage/framework/cache/data storage/framework/sessions storage/framework/views storage/logs bootstrap/cache
if [ -z "${APP_KEY:-}" ]; then
    if [ ! -s storage/app/docker-app-key ]; then
        (umask 077; php -r 'echo "base64:".base64_encode(random_bytes(32));' > storage/app/docker-app-key)
    fi
    export APP_KEY="$(cat storage/app/docker-app-key)"
fi
chown -R www-data:www-data storage bootstrap/cache
php artisan migrate --force --no-interaction
php artisan config:cache
php artisan view:cache
exec docker-php-entrypoint "$@"
