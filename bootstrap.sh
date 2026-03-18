#!/bin/bash
# ung-ung bootstrap script
# Run this ONCE after installing Flutter to set up the project

set -e

echo "웅웅 ung-ung — project bootstrap"
echo "================================"

# Check Flutter is installed
if ! command -v flutter &> /dev/null; then
    echo "❌ Flutter not found. Install it first:"
    echo "   brew install --cask flutter"
    echo "   flutter config --enable-macos-desktop"
    exit 1
fi

echo "✓ Flutter found: $(flutter --version --machine 2>/dev/null | python3 -c 'import sys,json; d=json.load(sys.stdin); print(d["frameworkVersion"])' 2>/dev/null || flutter --version | head -1)"

# Enable macOS desktop
flutter config --enable-macos-desktop

# Create Flutter project structure without overwriting our custom files
echo ""
echo "Setting up Flutter project structure..."

# flutter create with --org and custom settings
flutter create . \
  --org com.ungung \
  --project-name ung_ung \
  --platforms macos \
  --no-overwrite 2>/dev/null || flutter create . --platforms=macos

# Install dependencies
echo ""
echo "Installing dependencies..."
flutter pub get

echo ""
echo "✓ Bootstrap complete!"
echo ""
echo "Run the app with:"
echo "  flutter run -d macos"
