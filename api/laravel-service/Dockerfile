FROM php:8.2-fpm

ARG user=laravel
ARG workdir=/var/www/html

# Install system dependencies
RUN apt-get update && apt-get install -y \
    git \
    curl \
    libpng-dev \
    libonig-dev \
    libxml2-dev \
    libzip-dev \
    libicu-dev \
    zip \
    unzip \
    libpq-dev \
    nginx \
    && docker-php-ext-install pdo_mysql mbstring exif pcntl bcmath gd zip intl opcache \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Install Redis extension
RUN pecl install redis && docker-php-ext-enable redis

# Install Composer
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# Create system user
RUN useradd -G www-data,root -u 1000 -d /home/${user} -m ${user}
RUN mkdir -p /home/${user}/.composer && chown -R ${user}:www-data /home/${user}

# Set working directory
WORKDIR ${workdir}

# Copy application files
COPY --chown=${user}:www-data . /var/www/html

# Install PHP dependencies
RUN composer install --no-dev --optimize-autoloader --no-interaction

# Ensure writable framework directories exist
RUN mkdir -p \
        storage/framework/cache/data \
        storage/framework/sessions \
        storage/framework/views \
        storage/logs \
        bootstrap/cache \
    && chown -R ${user}:www-data /var/www/html/storage /var/www/html/bootstrap/cache

# Nginx + PHP-FPM entrypoint (serves HTTP on 8000)
COPY docker/nginx.conf /etc/nginx/conf.d/default.conf
COPY docker/entrypoint.sh /usr/local/bin/entrypoint.sh
COPY docker/start-web.sh /usr/local/bin/start-web.sh
RUN chmod +x /usr/local/bin/entrypoint.sh /usr/local/bin/start-web.sh \
    && rm -f /etc/nginx/sites-enabled/default

EXPOSE 8000

ENTRYPOINT ["entrypoint.sh"]
CMD ["start-web.sh"]
