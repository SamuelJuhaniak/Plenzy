#!/bin/sh
set -eu

cd /var/www/html

if [ -z "${APP_KEY:-}" ]; then
    unset APP_KEY
fi

mkdir -p \
    storage/app/private \
    storage/app/public \
    storage/framework/cache/data \
    storage/framework/sessions \
    storage/framework/views \
    storage/logs \
    bootstrap/cache

if [ ! -f vendor/autoload.php ]; then
    composer install --no-interaction --prefer-dist
fi

if [ ! -e public/storage ]; then
    php artisan storage:link --no-interaction
fi

chmod -R a+rwX storage bootstrap/cache

if ! grep -q '^APP_KEY=base64:' .env 2>/dev/null; then
    php artisan key:generate --force --no-interaction
fi

php artisan config:clear --no-interaction
php artisan view:clear --no-interaction
php artisan migrate --force --no-interaction

exec docker-php-entrypoint "$@"
