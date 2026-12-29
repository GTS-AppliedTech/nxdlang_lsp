#!/usr/bin/env bash
set -euo pipefail

# NXD Language Server installer
# Linux x86_64, ARM64, and i686

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
RELEASE_DIR="$REPO_ROOT/release"

case "$(uname -m)" in
    x86_64)
        ARCH="x86_64"
        ;;
    aarch64|arm64)
        ARCH="aarch64"
        ;;
    i386|i486|i586|i686)
        ARCH="i686"
        ;;
    *)
        echo "ERROR: Unsupported Linux architecture: $(uname -m)"
        exit 1
        ;;
esac

# Verify operating system
if [[ "$(uname -s)" != "Linux" ]]; then
    echo "ERROR: This installer supports Linux only."
    exit 1
fi

# Select release archive
case "$(uname -m)" in
    x86_64)
        ARCHIVE="nxdlang_lsp-linux-x86_64.tar.gz"
        ;;
    aarch64|arm64)
        ARCHIVE="nxdlang_lsp-aarch64-linux-gnu.tar.gz"
        ;;
    i386|i486|i586|i686)
        ARCHIVE="nxdlang_lsp-i686-linux-gnu.tar.gz"
        ;;
    *)
        echo "ERROR: Unsupported Linux architecture: $(uname -m)"
        exit 1
        ;;
esac

DEST="$HOME/.local/bin"
BINARY="$DEST/nxdlang_lsp"

echo "======================================"
echo "NXD Language Server Installer"
echo "======================================"

# Verify platform
if [[ "$(uname -s)" != "Linux" ]]; then
    echo "ERROR: Unsupported platform."
    exit 1
fi

# Verify release files
if [[ ! -f "$RELEASE_DIR/$ARCHIVE" ||
      ! -f "$RELEASE_DIR/SHA256SUMS" ]]; then
    echo "ERROR: Release archive or checksums missing."
    exit 1
fi

# Verify archive integrity
echo "Verifying SHA-256 checksum..."

(
    cd "$RELEASE_DIR"
    grep -F "  $ARCHIVE" SHA256SUMS | sha256sum -c -
)

# Prepare installation directory
mkdir -p "$DEST"

# Preserve existing installation
if [[ -f "$BINARY" ]]; then
    echo "Backing up existing installation..."
    cp -p "$BINARY" "$BINARY.bak"
fi

# Extract into a temporary directory
TEMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TEMP_DIR"' EXIT

tar -xzf "$RELEASE_DIR/$ARCHIVE" -C "$TEMP_DIR"

# Install executable
install -m 755 "$TEMP_DIR/nxdlang_lsp" "$BINARY"

echo
echo "NXD Language Server installed:"
echo "$BINARY"

# Check PATH
if command -v nxdlang_lsp >/dev/null 2>&1; then
    echo "PATH verification: OK"
else
    echo "WARNING: Add $DEST to your PATH."
fi

echo "Installation complete."