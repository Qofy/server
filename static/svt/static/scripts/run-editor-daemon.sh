#!/usr/bin/env bash
# Convenience script to build the Svelte app and run editor-web-daemon
# Usage: ./run-editor-daemon.sh [--port 8787] [--workspace /abs/path]

set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$HERE/.." && pwd)"

PORT=8787
WORKSPACE="$REPO_ROOT"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --port) PORT="$2"; shift 2;;
    --workspace) WORKSPACE="$2"; shift 2;;
    --help|-h) echo "Usage: $0 [--port 8787] [--workspace /path]"; exit 0;;
    *) echo "Unknown arg: $1"; exit 1;;
  esac
done

SVELTE_DIR="$REPO_ROOT"
SVELTE_APP_DIR="$REPO_ROOT"
# Adjust these relative paths if your repo layout differs
# The Svelte project lives at server/static/svt/static
SVELTE_APP_DIR="$REPO_ROOT/server/static/svt/static"

echo "Building Rust crates (lsp-bridge -> server -> base) and copying daemon..."

# If the user passed --workspace, use that as the repo root; otherwise REPO_ROOT stays as computed
REPO_ROOT="$WORKSPACE"

# locations relative to repo root - adjust if your layout differs
LSP_BRIDGE_DIR="$REPO_ROOT/lsp-bridge"
SERVER_DIR="$REPO_ROOT/server"
BASE_DIR="$REPO_ROOT/base"

# svelte app path under the (possibly updated) repo root
SVELTE_APP_DIR="$REPO_ROOT/server/static/svt/static"

set -x

if [[ -d "$LSP_BRIDGE_DIR" ]]; then
  echo "Building lsp-bridge..."
  (cd "$LSP_BRIDGE_DIR" && cargo build --release)
else
  echo "Skipping lsp-bridge: $LSP_BRIDGE_DIR not found"
fi

if [[ -d "$SERVER_DIR" ]]; then
  echo "Building server..."
  (cd "$SERVER_DIR" && cargo build --release)
else
  echo "Skipping server: $SERVER_DIR not found"
fi

if [[ -d "$BASE_DIR" ]]; then
  echo "Building base..."
  (cd "$BASE_DIR" && cargo build --release)
else
  echo "Skipping base: $BASE_DIR not found"
fi

# try to locate built daemon binary
POSSIBLE_DAEMON_PATHS=(
  "$BASE_DIR/target/release/editor-web-daemon"
  "$SERVER_DIR/target/release/editor-web-daemon"
  "$REPO_ROOT/target/release/editor-web-daemon"
)

DAEMON_BIN=""
for p in "${POSSIBLE_DAEMON_PATHS[@]}"; do
  if [[ -x "$p" ]]; then
    DAEMON_BIN="$p"
    break
  fi
done

if [[ -z "$DAEMON_BIN" ]]; then
  echo "Daemon binary not found in expected locations. Please build and copy editor-web-daemon to the repo root or one of the target/release dirs." >&2
  set +x
  exit 3
fi

echo "Found daemon: $DAEMON_BIN"

echo "Building Svelte app in: $SVELTE_APP_DIR"
npm --prefix "$SVELTE_APP_DIR" run build

ASSETS_DIR="$SVELTE_APP_DIR/dist"

if [[ ! -d "$ASSETS_DIR" ]]; then
  echo "Error: assets dir not found at $ASSETS_DIR" >&2
  set +x
  exit 2
fi

echo "Using ASSETS_DIR=$ASSETS_DIR"

# copy daemon next to script for ease of running
TARGET_RUN_DIR="$REPO_ROOT"
cp "$DAEMON_BIN" "$TARGET_RUN_DIR/editor-web-daemon"
chmod +x "$TARGET_RUN_DIR/editor-web-daemon"

export ASSETS_DIR

RUNNER_CMD="npm --prefix $SVELTE_APP_DIR run build"

echo "Running daemon with runner: $RUNNER_CMD on port $PORT"

"$TARGET_RUN_DIR/editor-web-daemon" \
  --workspace "$WORKSPACE" \
  --sandbox bwrap \
  --busybox /bin/busybox \
  --runner "$RUNNER_CMD" \
  --port "$PORT"
set +x
