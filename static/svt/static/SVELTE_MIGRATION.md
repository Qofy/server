Migration notes — Svelte conversion and how to serve from Rust

Files changed/added in this Svelte project:
- src/App.svelte — replaced starter template with a small router and header
- src/lib/router.js — tiny history-based router store (navigate, path)
- src/lib/BottomPanel.svelte — bottom panel UI (resizable, tabs)
- src/routes/Home.svelte — home route
- src/routes/Editor.svelte — editor placeholder route

Build output:
- dist/ (produced by `npm run build`)

How to run the build from the workspace root (recommended runner command):

npm --prefix server/static/svt/static run build

Suggested `editor-web-daemon` runner flag:
--runner "npm --prefix server/static/svt/static run build"

Suggested changes for Rust `main.rs` (example snippet). Update the path to match where your Rust crate is located.

// before
// let assets: PathBuf = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("static");
// if let Err(e) = vendor_bootstrap::ensure_vendor_assets(&assets).await { ... }
// let static_dir = ServeDir::new(&assets).append_index_html_on_directories(true);

// after (serve the Svelte build output)
let assets: PathBuf = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("server/static/svt/static/dist");
// skip vendor bootstrap if not needed
let static_dir = ServeDir::new(&assets).append_index_html_on_directories(true);

Notes:
- If your Rust crate root differs, adjust the join() path accordingly.
- You can also read the assets directory from an env var or CLI option to avoid hardcoding.

Helper script
-------------

There's a convenience script that builds the Svelte app and runs the daemon with ASSETS_DIR exported:

	server/static/svt/static/scripts/run-editor-daemon.sh

Make it executable and run it from anywhere (it defaults to port 8787 and the repo workspace):

	chmod +x server/static/svt/static/scripts/run-editor-daemon.sh
	server/static/svt/static/scripts/run-editor-daemon.sh

Pass --port or --workspace to override defaults.

