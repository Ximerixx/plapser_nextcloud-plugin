#!/bin/bash

# Plapser Calendar Sync - Nextcloud Plugin Installation Script

set -e

echo "Installing Plapser Calendar Sync Nextcloud Plugin..."

# Check if we're in the right directory
if [ ! -f "appinfo/info.xml" ]; then
    echo "Error: Please run this script from the plugin root directory"
    exit 1
fi

# Check if composer is available
if ! command -v composer &> /dev/null; then
    echo "Error: Composer is required but not installed"
    echo "Please install Composer first: https://getcomposer.org/"
    exit 1
fi

# Install PHP dependencies
echo "Installing PHP dependencies..."
composer install --no-dev --optimize-autoloader

# Set proper permissions
echo "Setting file permissions..."
find . -type f -exec chmod 644 {} \;
find . -type d -exec chmod 755 {} \;
chmod +x install.sh

echo "Installation completed!"
echo ""
echo "Next steps:"
echo "1. Copy this directory to your Nextcloud apps folder:"
echo "   cp -r . /path/to/nextcloud/apps/plapser_calendar"
echo ""
echo "2. Enable the app in Nextcloud:"
echo "   php occ app:enable plapser_calendar"
echo ""
echo "3. Configure the plugin in Admin → Plapser Calendar Sync"
echo ""
echo "For more information, see README.md"
