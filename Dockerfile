# Dockerfile
FROM php:8.4-apache

WORKDIR /var/www/html

# Install system dependencies
RUN apt-get update && apt-get install -y \
    libpng-dev \
    libjpeg-dev \
    libfreetype6-dev \
    libonig-dev \
    libxml2-dev \
    libaio1t64 \
    zip \
    unzip \
    git \
    curl \
    libpq-dev \
    && docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install \
        pdo_mysql \
        pdo_pgsql \
        pgsql \
        mbstring \
        exif \
        pcntl \
        bcmath \
        gd

RUN ln -sf /lib/x86_64-linux-gnu/libaio.so.1t64 /usr/lib/libaio.so.1

# Copy Oracle Instant Client from local directory
COPY docker/oracle/ /tmp/oracle/

# Install Oracle Instant Client 19c
RUN mkdir -p /opt/oracle \
    && cd /tmp/oracle \
    && unzip -q instantclient-basic-linux.x64-19.9.0.0.0dbru.zip -d /opt/oracle/ \
    && unzip -q instantclient-sdk-linux.x64-19.9.0.0.0dbru.zip -d /opt/oracle/ \
    && mv /opt/oracle/instantclient_19_9 /opt/oracle/instantclient \
    && cd /opt/oracle/instantclient \
    && ln -sf libclntsh.so.19.1 libclntsh.so \
    && ln -sf libocci.so.19.1 libocci.so \
    && rm -rf /tmp/oracle

# Install OCI8 PHP extension
RUN LD_LIBRARY_PATH=/opt/oracle/instantclient:$LD_LIBRARY_PATH \
    && echo "instantclient,/opt/oracle/instantclient" | pecl install oci8 \
    && echo "extension=oci8.so" > /usr/local/etc/php/conf.d/docker-php-ext-oci8.ini

# Set Oracle environment variables
ENV LD_LIBRARY_PATH=/opt/oracle/instantclient:${LD_LIBRARY_PATH}
ENV ORACLE_HOME=/opt/oracle/instantclient
ENV TNS_ADMIN=/opt/oracle/instantclient/network/admin
ENV NLS_LANG=AMERICAN_AMERICA.AL32UTF8

# Enable Apache Rewrite
RUN a2enmod rewrite

# Install Composer
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# Copy Laravel files
COPY . /var/www/html

# Permissions for Laravel
RUN chown -R www-data:www-data /var/www/html \
    && chmod -R 775 /var/www/html/storage /var/www/html/bootstrap/cache

EXPOSE 80
CMD ["apache2-foreground"]