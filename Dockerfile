FROM php:8.5-apache
RUN apt-get update -y && apt upgrade -y && apt-get install -y curl openssl zip git unzip lsb-release apt-transport-https ca-certificates wget nano
# Install extensions
RUN apt-get update && apt-get install -y \
    libcurl4-openssl-dev \
    libonig-dev \
    libicu-dev \
    libxml2-dev \
    libxslt1-dev \
    zlib1g-dev \
    libpng-dev \
    libjpeg-dev \
    libzip-dev \
    zlib1g-dev \
    libfreetype6-dev \
    pkg-config \
    zip unzip git \
    cron \
    && rm -rf /var/lib/apt/lists/*
RUN docker-php-ext-configure gd --with-freetype --with-jpeg
RUN apt-get clean && rm -rf /var/lib/apt/lists/*
RUN docker-php-ext-install \
      bcmath \
      gd \
      intl \
      pdo_mysql \
      soap \
      xsl \
      zip \
      sockets \
      ftp \
      pcntl
RUN pecl install xdebug && docker-php-ext-enable xdebug
# Config
RUN a2enmod rewrite headers expires deflate
COPY configFiles/000-default.conf /etc/apache2/sites-available/000-default.conf
# PHP Base Configuration
RUN cp "$PHP_INI_DIR/php.ini-development" "$PHP_INI_DIR/php.ini"
# Magento PHP Configuration
COPY ./configFiles/magento.ini $PHP_INI_DIR/conf.d/99-magento.ini
# Install composer
RUN apt-get update -y
COPY --from=composer:2.10.3 /usr/bin/composer /usr/local/bin/composer
RUN chown -R --silent :www-data /var/www/ && chmod -R --silent 775 /var/www/
# Start Cron and Apache
CMD ["sh", "-c", "service cron start && exec apache2-foreground"]
