FROM nginx:1.27.4

# Remove default nginx config and default index
RUN rm /etc/nginx/conf.d/default.conf \
    && rm /usr/share/nginx/html/index.html \
    && rm /usr/share/nginx/html/50x.html

# Copy Nginx configuration
COPY conf/conf.d /etc/nginx/conf.d/

# Create directories
RUN mkdir -p /usr/share/nginx/html/geoviewer \
    && mkdir -p /usr/share/nginx/html/database \
    && mkdir -p /usr/share/nginx/html/home

# Copy static files
COPY html/ /usr/share/nginx/html/

# Set permissions
RUN chmod -R 755 /usr/share/nginx/html 