FROM php:8.2-fpm

# 必要なシステムパッケージをインストール
RUN apt-get update && apt-get install -y \
    git \
    unzip \
    libpng-dev \
    libjpeg62-turbo-dev \
    libfreetype6-dev \
    libzip-dev \
    libicu-dev \
    libonig-dev \
    default-mysql-client \
    && rm -rf /var/lib/apt/lists/*

# PHP拡張をインストール
RUN docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install -j$(nproc) \
    gd \
    opcache \
    pdo \
    pdo_mysql \
    zip \
    intl \
    mbstring

# Composerをインストール
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# PHP設定をカスタマイズ
RUN { \
    echo 'memory_limit = 512M'; \
    echo 'upload_max_filesize = 64M'; \
    echo 'post_max_size = 64M'; \
    echo 'max_execution_time = 600'; \
    echo 'max_input_time = 600'; \
} > /usr/local/etc/php/conf.d/drupal.ini

# OPcache設定
RUN { \
    echo 'opcache.memory_consumption=256'; \
    echo 'opcache.interned_strings_buffer=16'; \
    echo 'opcache.max_accelerated_files=10000'; \
    echo 'opcache.revalidate_freq=0'; \
    echo 'opcache.validate_timestamps=1'; \
    echo 'opcache.fast_shutdown=1'; \
} > /usr/local/etc/php/conf.d/opcache-recommended.ini

# 作業ディレクトリを設定
WORKDIR /var/www/html

# Drupalをインストール
RUN composer create-project drupal/recommended-project:^10 . --no-interaction

# Drushをインストール
RUN composer require drush/drush --no-interaction

# ファイルのパーミッションを設定
RUN chown -R www-data:www-data /var/www/html \
    && chmod -R 755 /var/www/html

# sites/defaultディレクトリに書き込み権限を付与
RUN mkdir -p /var/www/html/web/sites/default/files \
    && chmod -R 777 /var/www/html/web/sites/default/files

EXPOSE 9000

CMD ["php-fpm"]

