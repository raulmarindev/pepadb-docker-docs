FROM nginx:1.27.5

# Install required packages for adding repositories
RUN apt-get update && apt-get install -y \
    apt-transport-https \
    lsb-release \
    ca-certificates \
    wget \
    gnupg

# Add Sury PHP repository
RUN wget -qO /etc/apt/trusted.gpg.d/php.gpg https://packages.sury.org/php/apt.gpg \
    && echo "deb https://packages.sury.org/php/ $(lsb_release -sc) main" | tee /etc/apt/sources.list.d/sury-php.list

# Install PHP-FPM and PostgreSQL PDO extension
RUN apt-get update && apt-get install -y \
    php8.4-fpm \
    php8.4-pgsql \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /run/php

# Configure PHP-FPM to use TCP socket (more reliable in Docker)
RUN sed -i 's|^listen = /run/php/php8.4-fpm.sock|listen = 127.0.0.1:9000|' /etc/php/8.4/fpm/pool.d/www.conf

# Configure PHP-FPM to pass environment variables to PHP scripts
RUN echo "env[POSTGRES_READER_PASSWORD] = \$POSTGRES_READER_PASSWORD" >> /etc/php/8.4/fpm/pool.d/www.conf \
    && echo "env[POSTGRES_DB] = \$POSTGRES_DB" >> /etc/php/8.4/fpm/pool.d/www.conf

# Remove default nginx config and default index
RUN rm /etc/nginx/conf.d/default.conf \
    && rm /usr/share/nginx/html/index.html \
    && rm /usr/share/nginx/html/50x.html

# Copy Nginx configuration
COPY conf/conf.d /etc/nginx/conf.d/

# Create directories
RUN mkdir -p /usr/share/nginx/html/geoviewer \
    && mkdir -p /usr/share/nginx/html/database \
    && mkdir -p /usr/share/nginx/html/home \
    && mkdir -p /usr/share/nginx/html/api \
    && mkdir -p /etc/nginx/certs

# Copy static files
COPY html/ /usr/share/nginx/html/

# Copy certificates
COPY certs/ /etc/nginx/certs/

# Set permissions
RUN chmod -R 755 /usr/share/nginx/html \
    && chmod 600 /etc/nginx/certs/nginx-selfsigned.key \
    && chmod 644 /etc/nginx/certs/nginx-selfsigned.crt

# Start both PHP-FPM and Nginx
CMD php-fpm8.4 && nginx -g "daemon off;"
