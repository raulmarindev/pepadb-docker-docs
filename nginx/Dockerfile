FROM nginx:1.27.4

# Copy Nginx configuration
COPY conf/conf.d /etc/nginx/conf.d/

# Create directories
RUN mkdir -p /usr/share/nginx/html/geoviewer

# Copy static files
COPY html/ /usr/share/nginx/html/

# Set permissions
RUN chmod -R 755 /usr/share/nginx/html 