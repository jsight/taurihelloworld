# Building Tauri Apps with Phoenix LiveView: Complete Guide

This document captures all learnings from building a production-ready Tauri desktop application with Phoenix LiveView as the backend.

## Table of Contents

- [Architecture Overview](#architecture-overview)
- [Critical Concepts](#critical-concepts)
- [Common Pitfalls & Solutions](#common-pitfalls--solutions)
- [Build Configuration](#build-configuration)
- [Development Workflow](#development-workflow)
- [Production Build Process](#production-build-process)
- [Testing & Debugging](#testing--debugging)
- [Distribution](#distribution)

---

## Architecture Overview

### How It Works

Phoenix LiveView + Tauri creates a **hybrid architecture**:

1. **Phoenix Server**: Runs embedded in the app (localhost:4000)
2. **Tauri Shell**: Native window wrapping a WebView
3. **WebView**: Connects to the local Phoenix server
4. **Communication**: Standard HTTP/WebSocket (no special IPC needed)

```
┌─────────────────────────────────────┐
│   Tauri .app Bundle                 │
│  ┌───────────────────────────────┐  │
│  │  WebView (localhost:4000)     │  │
│  └───────────────────────────────┘  │
│           ↕ HTTP/WS                  │
│  ┌───────────────────────────────┐  │
│  │  Phoenix Server (embedded)    │  │
│  │  - Elixir Runtime             │  │
│  │  - LiveView                   │  │
│  │  - SQLite Database            │  │
│  └───────────────────────────────┘  │
└─────────────────────────────────────┘
```

### Key Insight

**You're NOT building a static web app.** Phoenix LiveView is server-side rendered, so you need a running server. This means:

- ❌ Don't point Tauri at static files
- ✅ Bundle a complete Phoenix release
- ✅ Start the server when the app launches
- ✅ Connect WebView to localhost

---

## Critical Concepts

### 1. Phoenix Releases vs Development Mode

| Aspect | Development (`mix phx.server`) | Production (Release) |
|--------|-------------------------------|---------------------|
| Runtime | Requires Mix/Elixir installed | Self-contained |
| Binary | None - runs from source | Single executable |
| Config | Compile-time + runtime | Runtime only (config/runtime.exs) |
| Dependencies | In `deps/` directory | Bundled in release |
| Size | N/A | ~40MB for basic app |

**Important**: Mix cannot be used in production builds because end users won't have Elixir installed.

### 2. Configuration Files

#### `config/runtime.exs` - THE CRITICAL FILE

This file runs when the release starts. **Key rules:**

```elixir
# ❌ WRONG - Cannot use defp in config files
defp get_secret do
  # ...
end

# ✅ CORRECT - Use anonymous functions
get_secret = fn ->
  # ...
end

# ✅ CORRECT - Call with .() syntax
secret_key_base = get_secret.()
```

**Why this matters**: `runtime.exs` is evaluated as a script, not a module. You can't use `defp`, `def`, or module-level functions. Use anonymous functions assigned to variables instead.

#### `src-tauri/tauri.conf.json`

Critical settings:

```json
{
  "build": {
    "devUrl": "http://localhost:4000",  // For dev mode
    "beforeDevCommand": "",              // Leave empty, handle separately
    "beforeBuildCommand": "mix assets.deploy"
  },
  "app": {
    "windows": [{
      "url": "http://localhost:4000"   // Where WebView connects
    }]
  },
  "bundle": {
    "resources": [
      "phoenix_release"  // Bundle the Phoenix release
    ]
  }
}
```

**Don't use `frontendDist`** - that's for static files. Phoenix LiveView is dynamic.

### 3. Database Configuration

For desktop apps using SQLite:

```elixir
# config/runtime.exs
if config_env() == :prod do
  # Store DB in user's home directory
  database_path = Path.join([System.user_home!(), ".todo_app", "todo_app.db"])

  # Create directory if it doesn't exist
  database_path |> Path.dirname() |> File.mkdir_p!()

  config :todo_app, TodoApp.Repo,
    database: database_path,
    pool_size: 5
end
```

**Why home directory?**
- macOS apps are sandboxed - can't write to application directory
- Survives app updates
- One database per user
- Easy to find for debugging

### 4. Release Configuration

In `mix.exs`:

```elixir
def project do
  [
    # ... other config
    releases: [
      todo_app: [
        include_executables_for: [:unix],
        applications: [runtime_tools: :permanent],
        steps: [:assemble, :tar]  # Create tarball for extraction
      ]
    ]
  ]
end
```

**The `:tar` step is critical** - it creates a tarball you can extract and bundle with Tauri.

---

## Common Pitfalls & Solutions

### Problem 1: "asset not found: index.html"

**Symptom**: App launches but shows error about missing index.html

**Cause**: Tauri is looking for static files, but Phoenix LiveView needs a running server

**Solution**:
```json
// tauri.conf.json
{
  "build": {
    "devUrl": "http://localhost:4000",  // Not a static path
    // Don't use "frontendDist"
  }
}
```

### Problem 2: App Hangs on Launch

**Symptom**: App window never appears, process hangs

**Cause**: Phoenix server isn't starting or isn't ready

**Solutions**:

1. **Check server startup in Rust code**:
```rust
// src-tauri/src/lib.rs
fn start_phoenix_server() -> Result<Child, std::io::Error> {
    if cfg!(debug_assertions) {
        // Development: use mix phx.server
        Command::new("sh").arg("-c").arg("cd .. && mix phx.server").spawn()
    } else {
        // Production: use release binary
        let phoenix_bin = get_phoenix_binary_path();
        Command::new(phoenix_bin)
            .arg("start")
            .env("PHX_SERVER", "true")
            .spawn()
    }
}
```

2. **Wait for server to be ready**:
```rust
fn wait_for_server(port: u16, timeout_secs: u64) -> bool {
    let start = std::time::Instant::now();
    while start.elapsed().as_secs() < timeout_secs {
        if port_check::is_port_reachable(format!("localhost:{}", port)) {
            return true;
        }
        thread::sleep(Duration::from_millis(100));
    }
    false
}
```

See [src-tauri/src/lib.rs](src-tauri/src/lib.rs#L105-L115) for full implementation.

### Problem 3: "cannot invoke defp/2 outside module"

**Symptom**: Release crashes at startup with this error

**Cause**: Used `defp` in `config/runtime.exs`

**Solution**: Use anonymous functions instead (see [Configuration Files](#2-configuration-files) above)

### Problem 4: "database is locked"

**Symptom**: SQLite errors about locked database

**Cause**: Multiple processes trying to access same DB, or migrations running while server starts

**Solution**: Run migrations synchronously before starting server:
```rust
// Run migrations first
if let Err(e) = run_migrations() {
    eprintln!("Failed to run migrations: {}", e);
}

// Then start server
let _phoenix_process = start_phoenix_server()?;
```

See [src-tauri/src/lib.rs](src-tauri/src/lib.rs#L39-L67) for the migration runner.

### Problem 5: "Permission denied" During Build

**Symptom**: Tauri build fails with permission errors on Phoenix release files

**Cause**: Phoenix release creates files with restricted permissions that Tauri can't read

**Solution**: Clean and rebuild completely:
```bash
rm -rf src-tauri/phoenix_release
rm -rf src-tauri/target
rm -rf _build/prod
./build-macos.sh
```

The [build-macos.sh](build-macos.sh) script handles this correctly.

### Problem 6: Database Schema Missing (no such table)

**Symptom**: App starts but shows "no such table: todos" error

**Cause**: Migrations haven't run

**Solution**: Automatically run migrations on startup (see Problem 4 solution)

---

## Build Configuration

### Required Dependencies

#### Elixir (mix.exs)

```elixir
defp deps do
  [
    {:phoenix, "~> 1.8"},
    {:phoenix_live_view, "~> 1.1"},
    {:ecto_sql, "~> 3.13"},
    {:ecto_sqlite3, "~> 0.10"},  # SQLite for desktop
    {:phoenix_html, "~> 4.1"},
    {:tailwind, "~> 0.3", runtime: Mix.env() == :dev},
    {:esbuild, "~> 0.10", runtime: Mix.env() == :dev},
    # ... other deps
  ]
end
```

**Note**: Use SQLite (`ecto_sqlite3`), not PostgreSQL, for desktop apps.

#### Rust (src-tauri/Cargo.toml)

```toml
[dependencies]
tauri = { version = "2.9.5", features = [] }
tauri-plugin-log = "2"
port_check = "0.2"  # To check if server is ready
```

**The `port_check` crate is essential** for waiting until Phoenix is ready.

#### Node (package.json)

```json
{
  "dependencies": {
    "@tauri-apps/cli": "^2.9.6"
  },
  "scripts": {
    "dev": "./dev.sh",
    "build": "tauri build",
    "build:macos": "./build-macos.sh"
  }
}
```

### Build Scripts

#### [build-macos.sh](build-macos.sh)

The complete production build process:

```bash
#!/bin/bash
set -e

# 1. Build Phoenix release
export MIX_ENV=prod
export PHX_SERVER=true
mix assets.deploy
mix release --overwrite

# 2. Extract release for bundling
rm -rf src-tauri/phoenix_release
mkdir -p src-tauri/phoenix_release
tar -xzf _build/prod/todo_app-0.1.0.tar.gz -C src-tauri/phoenix_release

# 3. Build Tauri app
cd src-tauri
cargo tauri build --target aarch64-apple-darwin
```

**Key steps**:
1. Build production Phoenix release
2. Extract it to where Tauri can bundle it
3. Build Tauri app (which includes the Phoenix release)

#### [dev.sh](dev.sh)

Development workflow script:

```bash
#!/bin/bash
set -e

# Start Phoenix in background
mix phx.server &
PHOENIX_PID=$!

# Wait for server
for i in {1..30}; do
    if lsof -Pi :4000 -sTCP:LISTEN -t >/dev/null 2>&1; then
        break
    fi
    sleep 1
done

# Start Tauri
npx tauri dev

# Cleanup
kill $PHOENIX_PID 2>/dev/null || true
```

**Pro tip**: This script handles the coordination between Phoenix and Tauri automatically.

---

## Development Workflow

### Quick Start

```bash
# First time setup
mix deps.get
npm install

# Development
npm run dev  # Uses dev.sh script
# OR manually:
# Terminal 1: mix phx.server
# Terminal 2: npx tauri dev
```

### Hot Reload

Phoenix LiveView hot reload works automatically in development mode. Changes to:
- `.ex` files → Phoenix recompiles
- `.heex` templates → LiveView updates
- CSS/JS → esbuild rebuilds

Tauri will reload the WebView when it detects changes.

### Debugging

#### View Phoenix Logs

When running via Tauri, Phoenix logs appear in the Tauri console:

```bash
# Run from command line to see logs
"/path/to/Todo App.app/Contents/MacOS/app"
```

#### Common Debug Commands

```bash
# Check if Phoenix is running
lsof -i :4000

# Kill stuck Phoenix processes
pkill -f "mix phx.server"
# or
lsof -ti:4000 | xargs kill -9

# Check database
sqlite3 ~/.todo_app/todo_app.db ".tables"
sqlite3 ~/.todo_app/todo_app.db "SELECT * FROM todos;"

# Clean build artifacts
rm -rf _build/
rm -rf src-tauri/target/
rm -rf src-tauri/phoenix_release/
```

---

## Production Build Process

### Step-by-Step

1. **Build Phoenix Release**
   ```bash
   export MIX_ENV=prod
   export PHX_SERVER=true
   mix assets.deploy
   mix release --overwrite
   ```

   This creates: `_build/prod/todo_app-0.1.0.tar.gz`

2. **Extract Release**
   ```bash
   mkdir -p src-tauri/phoenix_release
   tar -xzf _build/prod/todo_app-0.1.0.tar.gz -C src-tauri/phoenix_release
   ```

   Structure created:
   ```
   src-tauri/phoenix_release/
   ├── bin/
   │   ├── todo_app      # Main executable
   │   └── migrate       # Migration script
   ├── lib/              # All compiled code
   ├── releases/         # Release config
   └── erts-X.Y.Z/       # Erlang runtime
   ```

3. **Build Tauri App**
   ```bash
   cd src-tauri
   cargo tauri build --target aarch64-apple-darwin
   ```

   This bundles everything into:
   ```
   Todo App.app/
   ├── Contents/
   │   ├── MacOS/
   │   │   └── app              # Tauri executable
   │   └── Resources/
   │       └── phoenix_release/  # Complete Phoenix release
   ```

4. **Result**
   - `.app` bundle at: `src-tauri/target/aarch64-apple-darwin/release/bundle/macos/Todo App.app`
   - DMG installer at: `src-tauri/target/aarch64-apple-darwin/release/bundle/dmg/`

### Or Use the Build Script

```bash
./build-macos.sh  # Does all of the above
```

See [build-macos.sh](build-macos.sh) for implementation.

---

## Testing & Debugging

### Manual Testing

1. **Build the app**
   ```bash
   ./build-macos.sh
   ```

2. **Run with debug output**
   ```bash
   "/path/to/Todo App.app/Contents/MacOS/app" 2>&1
   ```

3. **What to look for**:
   ```
   ✅ "Running migrations from: ..."
   ✅ "Starting Phoenix from: ..."
   ✅ "Running TodoAppWeb.Endpoint with Bandit"
   ✅ "Access TodoAppWeb.Endpoint at http://localhost:4000"
   ✅ "GET / → Sent 200"
   ✅ "CONNECTED TO Phoenix.LiveView.Socket"

   ❌ "Permission denied"
   ❌ "database is locked"
   ❌ "no such table"
   ❌ "cannot invoke defp/2 outside module"
   ❌ "Failed to start Phoenix server"
   ```

### Automated Testing

Test the Phoenix app normally:
```bash
mix test
```

For Tauri integration tests, you'd typically:
1. Start Phoenix separately
2. Run Tauri in test mode
3. Use WebDriver or similar to interact

(Not implemented in this project, but feasible)

---

## Distribution

### Creating a DMG

Use the included script:

```bash
./create-dmg.sh
# or
npm run create-dmg
```

This creates an installer DMG with:
- Application icon
- Drag-to-Applications link
- Professional appearance

See [create-dmg.sh](create-dmg.sh) for implementation.

### Code Signing (Required for Distribution)

For apps distributed outside your machine:

1. **Join Apple Developer Program** ($99/year)

2. **Create Developer ID Certificate**
   - Xcode → Preferences → Accounts → Manage Certificates
   - Create "Developer ID Application" certificate

3. **Configure in tauri.conf.json**:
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

4. **Build** (signing happens automatically):
   ```bash
   npx tauri build
   ```

### Notarization (Required for Distribution)

For apps distributed outside Mac App Store:

```bash
# Submit for notarization
xcrun notarytool submit "Todo-App-0.1.0.dmg" \
  --apple-id "your@email.com" \
  --team-id "TEAM_ID" \
  --password "app-specific-password" \
  --wait

# Staple the ticket
xcrun stapler staple "Todo-App-0.1.0.dmg"
```

See [BUILD.md](BUILD.md#notarization-required-for-distribution) for details.

---

## Quick Reference

### File Structure

```
your-app/
├── assets/               # Frontend assets
│   ├── css/
│   └── js/
├── config/
│   └── runtime.exs      # ⚠️ CRITICAL: Must use anonymous functions
├── lib/                 # Phoenix application
├── priv/
│   ├── repo/migrations/ # Database migrations
│   └── static/          # Static assets (after build)
├── src-tauri/          # Tauri configuration
│   ├── src/
│   │   └── lib.rs      # Server startup logic
│   ├── Cargo.toml      # Rust dependencies
│   └── tauri.conf.json # Tauri config
├── build-macos.sh      # Production build script
├── create-dmg.sh       # DMG creation script
├── dev.sh              # Development script
├── mix.exs             # Elixir project config
└── package.json        # npm scripts
```

### Command Cheat Sheet

```bash
# Development
npm run dev                    # Start dev environment
mix phx.server                # Phoenix only
npx tauri dev                 # Tauri only

# Building
./build-macos.sh              # Complete production build
mix release                   # Phoenix release only
cargo tauri build             # Tauri only

# Cleaning
rm -rf _build/ src-tauri/target/ src-tauri/phoenix_release/

# Debugging
lsof -i :4000                 # Check if Phoenix is running
"/path/to/app" 2>&1          # Run with debug output
sqlite3 ~/.your_app/db.db    # Inspect database

# Distribution
./create-dmg.sh               # Create DMG installer
```

### Common Issues Quick Fix

| Issue | Fix |
|-------|-----|
| "asset not found: index.html" | Remove `frontendDist` from tauri.conf.json |
| App hangs on launch | Check Phoenix server starts in lib.rs |
| "cannot invoke defp/2" | Use anonymous functions in runtime.exs |
| "database locked" | Run migrations before starting server |
| "Permission denied" build | Clean all build artifacts and rebuild |
| "no such table" | Ensure migrations run on startup |

---

## Key Takeaways

1. **Phoenix LiveView is NOT static** - You need a running server, not static HTML files

2. **Use Phoenix releases** - Don't try to bundle Mix/Elixir with the app

3. **runtime.exs is special** - Use anonymous functions, not `defp`

4. **Start server before connecting** - Use `port_check` to wait for Phoenix

5. **Bundle the complete release** - Use `resources: ["phoenix_release"]` in tauri.conf.json

6. **Store data in home directory** - macOS apps can't write to their own bundle

7. **Run migrations automatically** - Users shouldn't need manual setup

8. **Use build scripts** - Automation prevents mistakes (see [build-macos.sh](build-macos.sh))

9. **Test with debug output** - Run the binary directly to see what's happening

10. **Clean builds solve 90% of issues** - When in doubt, delete `_build/`, `target/`, and rebuild

---

## Additional Resources

- **Build Scripts**:
  - [build-macos.sh](build-macos.sh) - Production build
  - [dev.sh](dev.sh) - Development
  - [create-dmg.sh](create-dmg.sh) - DMG creation

- **Configuration Examples**:
  - [config/runtime.exs](config/runtime.exs) - Runtime configuration
  - [src-tauri/tauri.conf.json](src-tauri/tauri.conf.json) - Tauri config
  - [mix.exs](mix.exs) - Phoenix project config

- **Implementation Details**:
  - [src-tauri/src/lib.rs](src-tauri/src/lib.rs) - Server startup and migrations

- **Documentation**:
  - [BUILD.md](BUILD.md) - Detailed build instructions
  - [QUICKSTART.md](QUICKSTART.md) - Quick reference guide
  - [README.md](README.md) - Project overview

- **External Docs**:
  - [Tauri Documentation](https://tauri.app/)
  - [Phoenix Releases Guide](https://hexdocs.pm/phoenix/releases.html)
  - [Elixir Releases](https://hexdocs.pm/mix/Mix.Tasks.Release.html)

---

*Last updated: December 2025*
*Tauri: 2.9.5 | Phoenix: 1.8.3 | Elixir: 1.15+*
