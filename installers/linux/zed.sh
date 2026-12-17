#!/usr/bin/env bash
set -euo pipefail

# NXD Zed Integration Setup
# Linux x86_64
#
# Prepares Zed for local development-extension installation.
# Does not modify system Rust or existing Zed settings.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
EXTENSION="$REPO_ROOT/editors/zed"
RUSTUP="$HOME/.cargo/bin/rustup"

echo "======================================"
echo "NXD Zed Integration Setup"
echo "======================================"

# Verify platform
if [[ "$(uname -s)" != "Linux" ||
      "$(uname -m)" != "x86_64" ]]; then
    echo "ERROR: Unsupported platform."
    exit 1
fi

# Verify Zed
if ! command -v zed >/dev/null 2>&1; then
    echo "ERROR: Zed is not installed or is missing from PATH."
    exit 1
fi

# Verify NXD language server
if ! command -v nxdlang_lsp >/dev/null 2>&1; then
    echo "ERROR: Install nxdlang_lsp first."
    echo "Run: bash installers/linux/lsp.sh"
    exit 1
fi

# Verify extension files
for file in \
    extension.toml \
    Cargo.toml \
    src/lib.rs \
    languages/nxd/config.toml \
    languages/nxd/highlights.scm \
    languages/nxd/brackets.scm \
    languages/nxd/outline.scm
do
    if [[ ! -f "$EXTENSION/$file" ]]; then
        echo "ERROR: Missing extension file: $file"
        exit 1
    fi
done

# Verify Rustup
if [[ ! -x "$RUSTUP" ]]; then
    echo "ERROR: Rustup not found at $RUSTUP"
    echo "Install a Rustup-managed Rust toolchain first."
    exit 1
fi

# Verify WASM target
if ! "$RUSTUP" target list --installed |
     grep -Fxq "wasm32-wasip2"; then
    echo "ERROR: Rust target wasm32-wasip2 is missing."
    echo "Install it using:"
    echo "$RUSTUP target add wasm32-wasip2"
    exit 1
fi

echo
echo "Prerequisites verified."
echo "Zed extension: $EXTENSION"
echo "NXD LSP: $(command -v nxdlang_lsp)"
echo "Rustup: $RUSTUP"

echo
echo "Launching Zed with Rustup prioritized..."
echo
echo "In Zed:"
echo "  1. Open the command palette (Ctrl+Shift+P)."
echo "  2. Run: zed: install dev extension"
echo "  3. Select: $EXTENSION"
echo "  4. Wait for compilation to finish."
echo "  5. Restart Zed normally."
echo
echo "This launch does not modify your system PATH."

PATH="$HOME/.cargo/bin:$PATH" \
    zed "$REPO_ROOT"