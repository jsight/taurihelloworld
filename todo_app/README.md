# TodoApp

A Todo application built with Phoenix LiveView and Tauri for desktop.

## Development

### Web Development (Browser)

To run the app in your browser:

* Run `mix setup` to install and setup dependencies (first time only)
* Start Phoenix endpoint with `mix phx.server` or inside IEx with `iex -S mix phx.server`
* Visit [`localhost:4000`](http://localhost:4000) from your browser

### Desktop App (Development)

To run as a desktop application:

```bash
# Recommended: Use the dev script (handles Phoenix server automatically)
./dev.sh
# or
npm run dev

# Manual: Start Phoenix first, then Tauri in another terminal
# Terminal 1:
mix phx.server

# Terminal 2:
npx tauri dev
```

The desktop app will automatically start the Phoenix server and connect to it.

## Building for macOS

To build a standalone macOS .app bundle:

```bash
# Option 1: Use the build script (recommended)
./build-macos.sh

# Option 2: Use npm
npm run build:macos

# Option 3: Use Tauri directly
cd src-tauri
cargo tauri build
```

The built app will be located at:
```
src-tauri/target/aarch64-apple-darwin/release/bundle/macos/todo_app.app
```

You can then:
- Double-click the .app to run it
- Copy it to `/Applications` for permanent installation
- Create a DMG for distribution using `./create-dmg.sh` or `npm run create-dmg`

For detailed build instructions, see [BUILD.md](BUILD.md).

Ready to run in production? Please [check our deployment guides](https://hexdocs.pm/phoenix/deployment.html).

## Learn more

* Official website: https://www.phoenixframework.org/
* Guides: https://hexdocs.pm/phoenix/overview.html
* Docs: https://hexdocs.pm/phoenix
* Forum: https://elixirforum.com/c/phoenix-forum
* Source: https://github.com/phoenixframework/phoenix
