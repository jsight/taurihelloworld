#!/bin/bash

# Script to create a DMG installer for Todo App

set -e

echo "Creating DMG installer for Todo App..."
echo ""

# Check if the app bundle exists
APP_PATH="src-tauri/target/aarch64-apple-darwin/release/bundle/macos/Todo App.app"
if [ ! -d "$APP_PATH" ]; then
    echo "Error: App bundle not found at $APP_PATH"
    echo "Please build the app first using ./build-macos.sh"
    exit 1
fi

# Check if create-dmg is installed
if ! command -v create-dmg &> /dev/null; then
    echo "create-dmg is not installed."
    echo "Installing create-dmg via Homebrew..."

    if ! command -v brew &> /dev/null; then
        echo "Error: Homebrew is not installed."
        echo "Please install Homebrew from https://brew.sh or create-dmg manually"
        exit 1
    fi

    brew install create-dmg
fi

# Get version from mix.exs
VERSION=$(grep -m 1 'version:' mix.exs | sed 's/.*version: "\(.*\)".*/\1/')
DMG_NAME="Todo-App-${VERSION}.dmg"

echo "Creating DMG: $DMG_NAME"

# Remove old DMG if it exists
[ -f "$DMG_NAME" ] && rm "$DMG_NAME"

# Create DMG
create-dmg \
  --volname "Todo App" \
  --volicon "$APP_PATH/Contents/Resources/icon.icns" \
  --window-pos 200 120 \
  --window-size 800 400 \
  --icon-size 100 \
  --icon "Todo App.app" 200 190 \
  --hide-extension "Todo App.app" \
  --app-drop-link 600 185 \
  "$DMG_NAME" \
  "$APP_PATH"

echo ""
echo "DMG created successfully: $DMG_NAME"
echo ""
echo "You can now distribute this DMG to users."
echo "Double-clicking it will mount the installer and show the app."
