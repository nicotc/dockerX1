# Imagen base oficial de FrankenPHP (PHP 8.4 + Debian Bookworm)
FROM dunglas/frankenphp:1-php8.4-bookworm

# Extensiones PHP
RUN install-php-extensions \
    bcmath \
    bz2 \
    calendar \
    exif \
    gd \
    intl \
    mbstring \
    opcache \
    pcntl \
    pdo_mysql \
    pdo_pgsql \
    redis \
    soap \
    sockets \
    zip

# Utilidades + Composer
RUN apt-get update && apt-get install -y \
    git unzip curl \
 && curl -sS https://getcomposer.org/installer | php -- --install-dir=/usr/local/bin --filename=composer \
 && apt-get clean && rm -rf /var/lib/apt/lists/*

# Alineamos con el working_dir del compose
WORKDIR /app/laravel
