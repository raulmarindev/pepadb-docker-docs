#!/bin/bash

# Script to toggle between under construction and normal mode
# Usage: ./scripts/toggle-construction.sh [on|off|status]

set -e

CONTAINER_NAME="pepadb_nginx"
CONFIG_DIR="nginx/conf/conf.d"
DEFAULT_CONFIG="$CONFIG_DIR/default.conf"
CONSTRUCTION_CONFIG="$CONFIG_DIR/construction.conf.template"
NORMAL_CONFIG="$CONFIG_DIR/normal.conf.template"

# Function to check current mode
check_mode() {
    if grep -q "Under construction page for main routes" "$DEFAULT_CONFIG" 2>/dev/null; then
        echo "construction"
    else
        echo "normal"
    fi
}

# Function to enable construction mode
enable_construction() {
    echo "🚧 Enabling under construction mode..."
    
    if [ ! -f "$CONSTRUCTION_CONFIG" ]; then
        echo "❌ Error: Construction configuration not found at $CONSTRUCTION_CONFIG"
        exit 1
    fi
    
    # Replace default config with construction config
    cp "$CONSTRUCTION_CONFIG" "$DEFAULT_CONFIG"
    echo "✅ Under construction configuration applied"
    
    # Reload nginx if container is running
    if docker ps | grep -q "$CONTAINER_NAME"; then
        echo "🔄 Reloading nginx configuration..."
        docker exec "$CONTAINER_NAME" nginx -s reload
        echo "✅ Nginx configuration reloaded"
    else
        echo "⚠️  Nginx container not running. Changes will apply on next startup."
    fi
    
    echo ""
    echo "🌐 Site Status:"
    echo "   • Main site: Under Construction"
    echo "   • Geoviewer: Under Construction" 
    echo "   • Database: Under Construction"
    echo "   • GeoServer: Under Construction"
    echo "   • Adminer: ✅ ACCESSIBLE at /adminer"
}

# Function to disable construction mode (restore normal)
disable_construction() {
    echo "🔧 Disabling under construction mode..."
    
    if [ ! -f "$NORMAL_CONFIG" ]; then
        echo "❌ Error: Normal configuration not found at $NORMAL_CONFIG"
        exit 1
    fi
    
    # Replace default config with    config
    cp "$NORMAL_CONFIG" "$DEFAULT_CONFIG"
    echo "✅ Normal configuration applied"
    
    # Reload nginx if container is running
    if docker ps | grep -q "$CONTAINER_NAME"; then
        echo "🔄 Reloading nginx configuration..."
        docker exec "$CONTAINER_NAME" nginx -s reload
        echo "✅ Nginx configuration reloaded"
    else
        echo "⚠️  Nginx container not running. Changes will apply on next startup."
    fi
    
    echo ""
    echo "🌐 Site Status:"
    echo "   • Main site: ✅ ONLINE"
    echo "   • Geoviewer: ✅ ONLINE"
    echo "   • Database: ✅ ONLINE" 
    echo "   • GeoServer: ✅ ONLINE"
    echo "   • Adminer: ✅ ONLINE"
}

# Function to show current status
show_status() {
    local mode=$(check_mode)
    echo "🔍 Current Mode: $mode"
    
    if [ "$mode" = "construction" ]; then
        echo ""
        echo "🚧 UNDER CONSTRUCTION MODE ACTIVE"
        echo "   • Main applications are showing construction page"
        echo "   • Adminer remains accessible at /adminer"
        echo "   • Use './scripts/toggle-construction.sh off' to restore normal mode"
    else
        echo ""
        echo "✅ NORMAL MODE ACTIVE"
        echo "   • All applications are accessible"
        echo "   • Use './scripts/toggle-construction.sh on' to enable construction mode"
    fi
}

# Main script logic
case "${1:-status}" in
    "on"|"enable"|"construction")
        enable_construction
        ;;
    "off"|"disable"|"normal")
        disable_construction
        ;;
    "status"|"check")
        show_status
        ;;
    *)
        echo "Usage: $0 [on|off|status]"
        echo ""
        echo "Commands:"
        echo "  on/enable      - Enable under construction mode"
        echo "  off/disable    - Disable under construction mode (restore normal)"
        echo "  status/check   - Show current mode"
        echo ""
        show_status
        exit 1
        ;;
esac 