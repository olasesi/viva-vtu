#!/bin/sh
set -eu

cd /var/www/html

mkdir -p storage/logs bootstrap/cache
chown -R www-data:www-data storage/logs bootstrap/cache 2>/dev/null || true

if [ -z "${APP_KEY:-}" ]; then
  if [ "${APP_ENV:-production}" = "production" ]; then
    echo "ERROR: APP_KEY is not set" >&2
    exit 1
  fi
  APP_KEY="base64:$(php -r 'echo base64_encode(random_bytes(32));')"
  export APP_KEY
  echo "WARNING: APP_KEY was not set; generated an ephemeral key for this container."
fi

if [ "${RUN_MIGRATIONS:-false}" = "true" ]; then
  echo "Waiting for the database and running migrations..."
  attempt=1
  while ! php artisan migrate --force --no-interaction; do
    if [ "$attempt" -ge 30 ]; then
      echo "ERROR: database migrations failed after ${attempt} attempts" >&2
      exit 1
    fi
    echo "Migration attempt ${attempt} failed, retrying in 3s..."
    attempt=$((attempt + 1))
    sleep 3
  done

  # Seeders are idempotent; failures must not stop the service from starting.
  php artisan db:seed --force --no-interaction || true
fi

if [ "${CACHE_CONFIG:-false}" = "true" ]; then
  php artisan config:cache || true
  php artisan route:cache || true
  php artisan view:cache || true
fi

exec "$@"
