#!/bin/bash

# Build script for macOS Todo App

set -e

echo "Building Todo App for macOS..."
echo ""

# Check if we're in the right directory
if [ ! -f "mix.exs" ]; then
    echo "Error: Please run this script from the todo_app directory"
    exit 1
fi

# Step 1: Install dependencies if needed
echo "Step 1: Checking dependencies..."
if [ ! -d "deps" ] || [ ! -d "node_modules" ]; then
    echo "Installing dependencies..."
    mix deps.get
    npm install
fi

# Step 2: Build Phoenix release
echo ""
echo "Step 2: Building Phoenix release..."
export MIX_ENV=prod
export PHX_SERVER=true
mix assets.deploy
mix release --overwrite

# Step 3: Extract release to src-tauri/phoenix_release
echo ""
echo "Step 3: Preparing Phoenix release for bundling..."
rm -rf src-tauri/phoenix_release
mkdir -p src-tauri/phoenix_release
tar -xzf _build/prod/todo_app-0.1.0.tar.gz -C src-tauri/phoenix_release

# Step 4: Build the Tauri app
echo ""
echo "Step 4: Building macOS application..."
cd src-tauri
cargo tauri build --target aarch64-apple-darwin

echo ""
echo "Build complete!"
echo ""
echo "Your .app bundle is located at:"
echo "  src-tauri/target/aarch64-apple-darwin/release/bundle/macos/Todo App.app"
echo ""
echo "You can:"
echo "  1. Double-click to run it"
echo "  2. Copy it to /Applications"
echo "  3. Create a DMG for distribution"
