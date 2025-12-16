# Building Todo App for macOS

This guide covers building the Todo App as a standalone macOS application bundle.

## How It Works

This app combines Phoenix LiveView with Tauri:
- **Phoenix Server**: Runs embedded within the Tauri app (on localhost:4000)
- **Tauri**: Provides the native macOS window and WebView
- **Integration**: When you launch the app, Tauri automatically starts the Phoenix server and connects to it

The built .app bundle includes:
- The complete Elixir/Phoenix application
- All Elixir dependencies
- The Tauri wrapper (Rust binary)
- All assets and static files

## Prerequisites

- macOS (for building macOS apps)
- Rust and Cargo (install via [rustup](https://rustup.rs/))
- Elixir and Mix
- Node.js and npm
- Xcode Command Line Tools

## Quick Build

The easiest way to build the app:

```bash
./build-macos.sh
```

or

```bash
npm run build:macos
```

## Manual Build Process

If you prefer to build manually:

### 1. Install Dependencies

```bash
# Install Elixir dependencies
mix deps.get

# Install Node dependencies
npm install
```

### 2. Build the Application

```bash
# Build for your current architecture (recommended)
npx tauri build

# Or build for specific architecture
npx tauri build --target aarch64-apple-darwin  # Apple Silicon
npx tauri build --target x86_64-apple-darwin   # Intel
npx tauri build --target universal-apple-darwin # Universal binary
```

The build process will:
1. Run `mix assets.deploy` to compile and minify assets
2. Compile the Rust/Tauri backend
3. Bundle everything into a .app package

## Build Output

After a successful build, you'll find:

```
src-tauri/target/[architecture]/release/bundle/macos/Todo App.app
```

For example, on Apple Silicon:
```
src-tauri/target/aarch64-apple-darwin/release/bundle/macos/Todo App.app
```

## Installation Options

### Option 1: Run Directly
Double-click the .app bundle to run it.

### Option 2: Copy to Applications
```bash
cp -r "src-tauri/target/aarch64-apple-darwin/release/bundle/macos/Todo App.app" /Applications/
```

### Option 3: Create DMG for Distribution
```bash
# Install create-dmg if you haven't
brew install create-dmg

# Create DMG
create-dmg \
  --volname "Todo App" \
  --window-pos 200 120 \
  --window-size 800 400 \
  --icon-size 100 \
  --app-drop-link 600 185 \
  "Todo-App-Installer.dmg" \
  "src-tauri/target/aarch64-apple-darwin/release/bundle/macos/Todo App.app"
```

## Building for Distribution

For building apps to distribute to others:

### Code Signing (Required for Distribution)

1. Join the Apple Developer Program
2. Create a Developer ID certificate
3. Configure signing in `src-tauri/tauri.conf.json`:

```json
{
  "bundle": {
    "macOS": {
      "signing": {
        "identity": "Developer ID Application: Your Name (TEAM_ID)"
      }
    }
  }
}
```

4. Build with signing:
```bash
npx tauri build
```

### Notarization (Required for Distribution)

For apps distributed outside the Mac App Store, you need to notarize:

```bash
# After building and signing
xcrun notarytool submit "Todo-App-Installer.dmg" \
  --apple-id "your@email.com" \
  --team-id "TEAM_ID" \
  --password "app-specific-password" \
  --wait

# Staple the notarization ticket
xcrun stapler staple "Todo-App-Installer.dmg"
```

## Troubleshooting

### Build Fails with "command not found"
Make sure all prerequisites are installed:
```bash
rustc --version  # Should show Rust version
mix --version    # Should show Elixir/Mix version
node --version   # Should show Node version
```

### Assets Not Found
Ensure the Phoenix assets are built:
```bash
mix assets.deploy
```

### Code Signing Issues
For development builds, you can disable signing temporarily:
```bash
npx tauri build --no-sign
```

## Development vs Production Builds

### Development Build (Debug)
```bash
npx tauri build --debug
```
- Faster build time
- Larger binary size
- Includes debug symbols

### Production Build (Release)
```bash
npx tauri build
```
- Optimized for size and speed
- Smaller binary
- Better performance

## Clean Build

To start fresh:
```bash
# Clean Rust build artifacts
cd src-tauri
cargo clean
cd ..

# Clean Elixir build artifacts
mix clean

# Rebuild from scratch
./build-macos.sh
```
