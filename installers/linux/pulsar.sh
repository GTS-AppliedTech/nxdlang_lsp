#!/usr/bin/env bash
set -euo pipefail

# NXD Pulsar Integration Setup
# Linux x86_64
#
# Installs the NXD Tree-sitter and LSP packages using symlinks.
# Preserves existing Pulsar packages and system files.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

LANGUAGE_PKG="$REPO_ROOT/editors/pulsar"
LSP_PKG="$REPO_ROOT/editors/pulsar-ide-nxd"
PULSAR_PACKAGES="$HOME/.pulsar/packages"

echo "======================================"
echo "NXD Pulsar Integration Setup"
echo "======================================"

# Verify platform
if [[ "$(uname -s)" != "Linux" ||
      "$(uname -m)" != "x86_64" ]]; then
    echo "ERROR: Unsupported platform."
    exit 1
fi

# Verify prerequisites
for cmd in pulsar node npm; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "ERROR: Missing required command: $cmd"
        exit 1
    fi
done

# Verify NXD language server
if ! command -v nxdlang_lsp >/dev/null 2>&1; then
    echo "ERROR: nxdlang_lsp not found on PATH."
    echo "Install the NXD language server first."
    exit 1
fi

# Verify package sources
for file in \
    "$LANGUAGE_PKG/package.json" \
    "$LANGUAGE_PKG/grammars/modern-tree-sitter-nxd.cson" \
    "$LANGUAGE_PKG/grammars/tree-sitter-nxd/tree-sitter-nxd.wasm" \
    "$LSP_PKG/package.json" \
    "$LSP_PKG/package-lock.json" \
    "$LSP_PKG/lib/main.js"
do
    if [[ ! -f "$file" ]]; then
        echo "ERROR: Missing required file: $file"
        exit 1
    fi
done

# Preserve existing installations
for name in language-nxd pulsar-ide-nxd; do
    destination="$PULSAR_PACKAGES/$name"

    if [[ -e "$destination" || -L "$destination" ]]; then
        echo
        echo "Existing Pulsar package detected: $name"
        echo "No installation changes were made."
        echo "Resolve the existing installation before retrying."
        exit 0
    fi
done

echo
echo "Prerequisites verified."

# Install reproducible npm dependencies
echo
echo "Installing Pulsar LSP adapter dependencies..."

(
    cd "$LSP_PKG"
    npm ci
)

# Create package directory
mkdir -p "$PULSAR_PACKAGES"

# Link NXD packages with rollback on failure
LANGUAGE_LINK="$PULSAR_PACKAGES/language-nxd"
LSP_LINK="$PULSAR_PACKAGES/pulsar-ide-nxd"

ln -s "$LANGUAGE_PKG" "$LANGUAGE_LINK"

if ! ln -s "$LSP_PKG" "$LSP_LINK"; then
    echo "ERROR: Failed to link Pulsar LSP adapter."
    rm -f "$LANGUAGE_LINK"
    exit 1
fi

echo
echo "NXD Pulsar packages installed."

# Report security status
echo
echo "Checking npm dependency security..."

(
    cd "$LSP_PKG"
    npm audit --omit=dev || true
)

echo
echo "NOTE: The Pulsar language-client dependency has"
echo "previously reported inherited security vulnerabilities."
echo "Review the audit results before distributing this package."

# Check optional UI packages
echo
echo "Required UI packages for full LSP functionality:"
echo
echo "  atom-ide-datatip"
echo "  linter"
echo "  linter-ui-default"
echo
echo "Install missing packages using:"
echo
echo "  pulsar --package install atom-ide-datatip linter linter-ui-default"

# Verify package registration
echo
echo "Installed Pulsar packages:"
pulsar --package list | grep -E 'language-nxd|pulsar-ide-nxd'

echo
echo "Restart Pulsar to activate NXD support."
echo "Installation complete."