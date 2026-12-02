#!/bin/sh
set -eu
ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$ROOT"
command -v cc >/dev/null 2>&1 || { echo "A C compiler is required (Debian: build-essential)." >&2; exit 1; }
make clean
make
if command -v cargo >/dev/null 2>&1; then
  if [ -n "\${RUST_TARGET:-}" ]; then
    cargo build --manifest-path rust/Cargo.toml --release --target "$RUST_TARGET"
  else
    cargo build --manifest-path rust/Cargo.toml --release
  fi
else
  echo "cargo not found; skipping optional Rust utility build."
fi
echo "Native utility build finished. This does not create or test an OS ISO."
echo "For i386: install matching cross toolchains and run:"
echo "RUST_TARGET=i686-unknown-linux-gnu ./scripts/build-tools.sh"
