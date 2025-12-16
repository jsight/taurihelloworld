#!/bin/bash

# Development script for Todo App with Tauri

set -e

echo "Starting Todo App in development mode..."
echo ""

# Check if Phoenix is already running on port 4000
if lsof -Pi :4000 -sTCP:LISTEN -t >/dev/null 2>&1; then
    echo "Phoenix server is already running on port 4000"
    echo "Starting Tauri app..."
    npx tauri dev
else
    echo "Starting Phoenix server and Tauri app..."
    # Start Phoenix in background
    mix phx.server &
    PHOENIX_PID=$!

    # Wait for Phoenix to be ready
    echo "Waiting for Phoenix server to start..."
    for i in {1..30}; do
        if lsof -Pi :4000 -sTCP:LISTEN -t >/dev/null 2>&1; then
            echo "Phoenix server is ready!"
            break
        fi
        sleep 1
    done

    # Start Tauri
    npx tauri dev

    # Cleanup: kill Phoenix when Tauri exits
    kill $PHOENIX_PID 2>/dev/null || true
fi
