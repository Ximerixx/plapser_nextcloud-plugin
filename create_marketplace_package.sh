#!/bin/sh

# Simple Nextcloud plugin packager
set -e

PACKAGE_NAME="next_plugin"
BUILD_DIR="./build"
OUTPUT_FILE="./${PACKAGE_NAME}.tar.gz"

log_info() { echo "[INFO] $1"; }
log_success() { echo "[SUCCESS] $1"; }

# Validation
if [ ! -f "appinfo/info.xml" ]; then
    echo "[ERROR] appinfo/info.xml not found. Run from plugin root directory."
    exit 1
fi

# Cleanup
cleanup() {
    if [ -d "$BUILD_DIR" ]; then
        rm -rf "$BUILD_DIR"
    fi
}
trap cleanup EXIT

# Create build directory
mkdir -p "$BUILD_DIR"

log_info "Copying files..."

# Copy essential files only
cp -r appinfo "$BUILD_DIR/"
cp -r lib "$BUILD_DIR/"
cp -r templates "$BUILD_DIR/"
cp -r l10n "$BUILD_DIR/"
cp composer.json "$BUILD_DIR/"

# Copy README if it exists
if [ -f "README.md" ]; then
    cp README.md "$BUILD_DIR/"
fi

log_info "Generating integrity hashes..."

# Generate signature.json with file hashes
cat > "$BUILD_DIR/appinfo/signature.json" << EOF
{
    "files": {
EOF

# Generate hashes for all files
cd "$BUILD_DIR"
temp_file_list=$(mktemp)
find . -type f -not -path "./appinfo/signature.json" | sort > "$temp_file_list"

first=true
while read -r file; do
    if [ "$first" = true ]; then
        first=false
    else
        echo "," >> appinfo/signature.json
    fi
    
    file_hash=$(sha256sum "$file" | cut -d' ' -f1)
    file_size=$(stat -c%s "$file" 2>/dev/null || stat -f%z "$file" 2>/dev/null)
    escaped_file=$(echo "$file" | sed 's/\\/\\\\/g; s/"/\\"/g')
    
    echo "        \"$escaped_file\": {
            \"sha256\": \"$file_hash\",
            \"size\": $file_size
        }" >> appinfo/signature.json
done < "$temp_file_list"

rm "$temp_file_list"
cd - > /dev/null

# Close JSON
cat >> "$BUILD_DIR/appinfo/signature.json" << EOF

    }
}
EOF

log_info "Creating package..."

# Remove existing package
if [ -f "$OUTPUT_FILE" ]; then
    rm "$OUTPUT_FILE"
fi

# Create archive in parent directory
tar -czf "$OUTPUT_FILE" -C "$BUILD_DIR" .
package_size=$(du -h "$OUTPUT_FILE" | cut -f1)

# Clean up build directory
rm -rf "$BUILD_DIR"

echo
log_success "Package created: $OUTPUT_FILE ($package_size)"
echo "Hash: $(sha256sum "$OUTPUT_FILE" | cut -d' ' -f1)"