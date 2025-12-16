use std::process::{Command, Child};
use std::thread;
use std::time::Duration;
use std::env;
use std::path::PathBuf;

fn get_phoenix_binary_path() -> PathBuf {
  // In development, use mix phx.server
  // In production (bundled app), use the release binary
  if cfg!(debug_assertions) {
    return PathBuf::from("mix");
  }

  // Get the path to the bundled Phoenix release
  let mut path = env::current_exe().expect("Failed to get current exe path");
  path.pop(); // Remove the executable name

  #[cfg(target_os = "macos")]
  {
    // On macOS, the structure is: Todo App.app/Contents/MacOS/todo_app
    // We need to go to: Todo App.app/Contents/Resources/phoenix_release/bin/todo_app
    path.pop(); // Remove MacOS
    path.push("Resources");
    path.push("phoenix_release");
    path.push("bin");
    path.push("todo_app");
  }

  #[cfg(not(target_os = "macos"))]
  {
    path.push("phoenix_release");
    path.push("bin");
    path.push("todo_app");
  }

  path
}

fn run_migrations() -> Result<(), std::io::Error> {
  if cfg!(debug_assertions) {
    // Development mode: run mix ecto.migrate
    println!("Running migrations in development mode...");
    let status = Command::new("sh")
      .arg("-c")
      .arg("cd .. && mix ecto.migrate")
      .status()?;

    if !status.success() {
      eprintln!("Warning: Migrations failed in development mode");
    }
  } else {
    // Production mode: use the migrate script
    let mut migrate_path = get_phoenix_binary_path();
    migrate_path.pop(); // Remove todo_app
    migrate_path.push("migrate");

    println!("Running migrations from: {:?}", migrate_path);
    let status = Command::new(migrate_path)
      .status()?;

    if !status.success() {
      eprintln!("Warning: Migrations failed");
    }
  }

  Ok(())
}

fn start_phoenix_server() -> Result<Child, std::io::Error> {
  if cfg!(debug_assertions) {
    // Development mode: use mix phx.server
    #[cfg(target_os = "macos")]
    let child = Command::new("sh")
      .arg("-c")
      .arg("cd .. && mix phx.server")
      .spawn()?;

    #[cfg(target_os = "windows")]
    let child = Command::new("cmd")
      .args(["/C", "cd .. && mix phx.server"])
      .spawn()?;

    #[cfg(target_os = "linux")]
    let child = Command::new("sh")
      .arg("-c")
      .arg("cd .. && mix phx.server")
      .spawn()?;

    Ok(child)
  } else {
    // Production mode: use the release binary
    let phoenix_bin = get_phoenix_binary_path();
    println!("Starting Phoenix from: {:?}", phoenix_bin);

    let child = Command::new(phoenix_bin)
      .arg("start")
      .env("PHX_SERVER", "true")
      .env("RELEASE_NODE", "todo_app")
      .spawn()?;

    Ok(child)
  }
}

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

#[cfg_attr(mobile, tauri::mobile_entry_point)]
pub fn run() {
  tauri::Builder::default()
    .setup(|app| {
      if cfg!(debug_assertions) {
        app.handle().plugin(
          tauri_plugin_log::Builder::default()
            .level(log::LevelFilter::Info)
            .build(),
        )?;
      }

      // Run migrations first
      if let Err(e) = run_migrations() {
        eprintln!("Failed to run migrations: {}", e);
      }

      // Start Phoenix server
      let _phoenix_process = start_phoenix_server()
        .expect("Failed to start Phoenix server");

      // Wait for server to be ready
      if !wait_for_server(4000, 30) {
        eprintln!("Phoenix server failed to start within 30 seconds");
        std::process::exit(1);
      }

      Ok(())
    })
    .run(tauri::generate_context!())
    .expect("error while running tauri application");
}
