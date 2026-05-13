#!/usr/bin/env bash
set -euo pipefail

# Ensure nix is on PATH (it may not be when launched from inside a nix devshell)
if ! command -v nix &>/dev/null; then
  export PATH="/nix/var/nix/profiles/default/bin:$PATH"
fi

if ! command -v nix &>/dev/null; then
  echo "error: nix not found. Please install nix first: https://nixos.org/nix/install" >&2
  exit 1
fi

CMD="${1:-help}"

case "$CMD" in
  runserver)
    exec nix develop .#wasm --command bash -c 'make repl'
    ;;
  cursor)
    exec nix develop .#hls --command cursor /home/conor/dev/miso-sampler
    ;;
  watch)
    exec nix develop .#wasm --command bash -c 'make watch'
    ;;
  build)
    exec nix develop .#wasm --command bash -c 'make'
    ;;
  serve)
    exec nix develop --command bash -c 'make serve'
    ;;
  clean)
    exec nix develop --command bash -c 'make clean'
    ;;
  help|*)
    echo "Usage: ./dev.sh <command>"
    echo ""
    echo "Commands:"
    echo "  cursor      Launch Cursor IDE with the HLS devshell"
    echo "  runserver   Start the WASM GHCi dev server at http://127.0.0.1:8080"
    echo "  watch       Start ghciwatch for live-reload on file save"
    echo "  build       Build the WASM application to ./public"
    echo "  serve       Serve the built ./public directory"
    echo "  clean       Remove build artifacts"
    ;;
esac
