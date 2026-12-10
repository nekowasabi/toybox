#!/bin/sh
# Read-only preflight for the fizzbuzz CLI. Exits 0 when the instance is worth driving.
# Usage: sh doctor.sh
set -u

ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
BIN="$ROOT/target/release/fizzbuzz"

fail() { printf 'doctor: %s\n' "$1" >&2; exit 1; }

# 1. Host toolchain prerequisite.
command -v cargo >/dev/null 2>&1 || fail "cargo not on PATH (install Rust)"
command -v rustc >/dev/null 2>&1 || fail "rustc not on PATH (install Rust)"

# 2. Binary built and executable.
[ -x "$BIN" ] || fail "binary missing or not executable: $BIN (run: cargo build --release)"

# 3. Binary answers help.
"$BIN" --help >/dev/null 2>&1 || fail "'$BIN --help' did not exit 0"

# 4. Version output is well-formed.
version_line="$("$BIN" --version 2>/dev/null)" || fail "'$BIN --version' failed"
case "$version_line" in
  fizzbuzz\ *) ;;
  *) fail "unexpected version output: $version_line" ;;
esac

printf 'doctor: ok (%s)\n' "$version_line"