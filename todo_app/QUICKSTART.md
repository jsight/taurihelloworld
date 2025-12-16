# Todo App - Quick Start Guide

## First Time Setup

```bash
# Install all dependencies
mix setup
npm install
```

## Running the App

### Option 1: Run as Desktop App (Recommended)

```bash
npm run dev
```

This will:
1. Start the Phoenix server automatically
2. Launch the desktop app
3. Connect to Phoenix at localhost:4000

### Option 2: Run in Browser

```bash
# Terminal 1: Start Phoenix
mix phx.server

# Then open http://localhost:4000 in your browser
```

### Option 3: Manual (Two Terminals)

```bash
# Terminal 1: Start Phoenix
mix phx.server

# Terminal 2: Start Tauri
npx tauri dev
```

## Building for Distribution

**Important**: If you previously built the app and it hung on launch, you need to rebuild with the new Phoenix release system:

```bash
# Clean old builds
rm -rf src-tauri/target
rm -rf src-tauri/phoenix_release
rm -rf _build/prod

# Build macOS .app bundle (now includes Phoenix release)
./build-macos.sh

# Create DMG installer
./create-dmg.sh
```

The new build process:
1. Creates a standalone Phoenix release (doesn't require Mix/Elixir)
2. Bundles the entire Phoenix app inside the .app bundle
3. Database is stored in `~/.todo_app/todo_app.db` (user's home directory)
4. App is completely self-contained and portable

## What Happens on First Launch

When you run the app for the first time:
1. **Database Creation**: Creates `~/.todo_app/todo_app.db` in your home directory
2. **Migrations**: Automatically runs all database migrations
3. **Server Start**: Starts Phoenix server on localhost:4000
4. **App Opens**: Launches the native window with your todo app

All of this happens automatically - no manual setup required!

## Troubleshooting

### "asset not found: index.html"
This means the Phoenix server isn't running. Use `npm run dev` which handles this automatically.

### Port 4000 already in use
Kill the existing process:
```bash
lsof -ti:4000 | xargs kill -9
```

### Mix not found
Make sure Elixir is installed:
```bash
brew install elixir
```

### Rust/Cargo errors
Ensure Rust is installed:
```bash
curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh
```

## How It Works

This app combines:
- **Phoenix LiveView** - Provides the UI and backend logic
- **Tauri** - Wraps it in a native macOS window

When you run the app:
1. Tauri launches and starts the embedded Phoenix server
2. Phoenix runs on localhost:4000
3. Tauri's WebView connects to the Phoenix server
4. You get a native desktop app with Phoenix inside!
