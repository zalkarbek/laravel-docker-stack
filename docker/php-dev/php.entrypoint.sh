#!/usr/bin/env bash
set -euo pipefail

: "${APP_PATH:?APP_PATH не задан}"

# --- PHP зависимости ---
COMPOSER_HASH_FILE="${APP_PATH}/.composer_hash"
CURRENT_COMPOSER_HASH=$(md5sum "${APP_PATH}/composer.json" | awk '{ print $1 }')

if [ ! -d "${APP_PATH}/vendor" ]; then
    echo "PHP dependencies not found. Running composer install..."
    composer install --no-interaction --prefer-dist --optimize-autoloader
    echo "$CURRENT_COMPOSER_HASH" > "$COMPOSER_HASH_FILE"
else
    if [ -f "$COMPOSER_HASH_FILE" ]; then
        OLD_COMPOSER_HASH=$(cat "$COMPOSER_HASH_FILE")
    else
        OLD_COMPOSER_HASH=""
    fi

    if [ "$CURRENT_COMPOSER_HASH" != "$OLD_COMPOSER_HASH" ]; then
        echo "composer.json changed. Updating PHP dependencies..."
        composer install --no-interaction --prefer-dist --optimize-autoloader
        echo "$CURRENT_COMPOSER_HASH" > "$COMPOSER_HASH_FILE"
    else
        echo "PHP dependencies already up to date."
    fi
fi

# --- Node зависимости ---
NPM_HASH_FILE="${APP_PATH}/.npm_hash"
if [ -f "${APP_PATH}/package.json" ]; then
    CURRENT_NPM_HASH=$(md5sum "${APP_PATH}/package.json" | awk '{ print $1 }')

    if [ ! -d "${APP_PATH}/node_modules" ]; then
        echo "Node dependencies not found. Running npm install..."
        npm install --prefix "${APP_PATH}"
        echo "$CURRENT_NPM_HASH" > "$NPM_HASH_FILE"
    else
        if [ -f "$NPM_HASH_FILE" ]; then
            OLD_NPM_HASH=$(cat "$NPM_HASH_FILE")
        else
            OLD_NPM_HASH=""
        fi

        if [ "$CURRENT_NPM_HASH" != "$OLD_NPM_HASH" ]; then
            echo "package.json changed. Updating Node dependencies..."
            npm install --prefix "${APP_PATH}"
            echo "$CURRENT_NPM_HASH" > "$NPM_HASH_FILE"
        else
            echo "Node dependencies already up to date."
        fi
    fi
fi

# --- Run migrations if new/changed migrations exist ---
MIGRATIONS_DIR="${APP_PATH}/database/migrations"
MIGRATIONS_HASH_FILE="${APP_PATH}/.migrations_hash"

if [ -d "${MIGRATIONS_DIR}" ]; then
    # Aggregate hash of all migration files (sorted)
    if find "${MIGRATIONS_DIR}" -type f | read -r; then
        # There are files — compute aggregate hash
        CURRENT_MIGRATIONS_HASH=$(find "${MIGRATIONS_DIR}" -type f -exec md5sum {} + | sort | md5sum | awk '{print $1}')
    else
        CURRENT_MIGRATIONS_HASH=""
    fi

    if [ -z "$CURRENT_MIGRATIONS_HASH" ]; then
        echo "No migration files found in ${MIGRATIONS_DIR}."
    else
        if [ -f "${MIGRATIONS_HASH_FILE}" ]; then
            OLD_MIGRATIONS_HASH=$(cat "${MIGRATIONS_HASH_FILE}")
        else
            OLD_MIGRATIONS_HASH=""
        fi

        if [ "$CURRENT_MIGRATIONS_HASH" != "$OLD_MIGRATIONS_HASH" ]; then
            echo "Detected new/changed migrations. Running php artisan migrate..."
            # Run migrations (force to bypass confirmation in non-interactive env)
            php "${APP_PATH}/artisan" migrate --no-interaction --force || {
                echo "Migration command failed!" >&2
                exit 1
            }
            # Update stored hash
            echo "$CURRENT_MIGRATIONS_HASH" > "${MIGRATIONS_HASH_FILE}"
        else
            echo "Migrations up to date; no action required."
        fi
    fi
else
    echo "Migrations directory not found at ${MIGRATIONS_DIR}; skipping migrations."
fi

# --- Laravel cache clearing ---
echo "🔹 Clearing Laravel cache..."
php "${APP_PATH}/artisan" cache:clear --no-interaction || true

echo "🔹 Clearing Laravel config cache..."
php "${APP_PATH}/artisan" config:clear --no-interaction || true

echo "🔹 Clearing Laravel route cache..."
php "${APP_PATH}/artisan" route:clear --no-interaction || true

# --- Start dev mode ---
echo "🚀 Starting Laravel dev mode (composer run dev)..."
composer run dev

