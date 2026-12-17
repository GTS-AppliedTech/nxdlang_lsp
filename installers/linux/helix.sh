#!/usr/bin/env bash
set -euo pipefail

# NXD Helix Integration Setup
# Linux x86_64
#
# Installs the NXD Tree-sitter parser and Helix queries.
# Preserves existing Helix configuration.
# Does not modify system-managed editor files.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

GRAMMAR="$REPO_ROOT/grammars/tree-sitter-nxd"
HELIX_FILES="$REPO_ROOT/editors/helix"
HELIX_CONFIG="$HOME/.config/helix"
HELIX_RUNTIME="$HELIX_CONFIG/runtime"
LANGUAGES_FILE="$HELIX_CONFIG/languages.toml"

echo "======================================"
echo "NXD Helix Integration Setup"
echo "======================================"

# Verify platform
if [[ "$(uname -s)" != "Linux" ||
      "$(uname -m)" != "x86_64" ]]; then
    echo "ERROR: Unsupported platform."
    exit 1
fi

# Verify prerequisites
for command in hx gcc nm; do
    if ! command -v "$command" >/dev/null 2>&1; then
        echo "ERROR: Missing required command: $command"
        exit 1
    fi
done

# Locate NXD language server
if command -v nxdlang_lsp >/dev/null 2>&1; then
    NXD_LSP="$(command -v nxdlang_lsp)"
elif [[ -x "$REPO_ROOT/target/release/nxdlang_lsp" ]]; then
    NXD_LSP="$REPO_ROOT/target/release/nxdlang_lsp"
else
    echo "ERROR: nxdlang_lsp not found."
    echo "Build or install the NXD language server first."
    exit 1
fi

# Verify grammar files
for file in \
    src/parser.c \
    src/scanner.c \
    src/tree_sitter/parser.h
do
    if [[ ! -f "$GRAMMAR/$file" ]]; then
        echo "ERROR: Missing grammar file: $file"
        exit 1
    fi
done

# Verify query files
for file in highlights.scm indents.scm textobjects.scm; do
    if [[ ! -f "$HELIX_FILES/queries/nxd/$file" ]]; then
        echo "ERROR: Missing Helix query: $file"
        exit 1
    fi
done

# Preserve existing NXD installations
if [[ -f "$LANGUAGES_FILE" ]] &&
   grep -Eq '^[[:space:]]*name[[:space:]]*=[[:space:]]*"nxd"' \
       "$LANGUAGES_FILE"; then
    echo
    echo "NXD is already configured in Helix."
    echo "No files were modified."
    echo
    hx --health nxd
    exit 0
fi

# Compile parser before modifying configuration
TEMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TEMP_DIR"' EXIT

gcc -std=c11 -fPIC -O2 -shared \
    -I "$GRAMMAR/src" \
    "$GRAMMAR/src/parser.c" \
    "$GRAMMAR/src/scanner.c" \
    -o "$TEMP_DIR/nxd.so"

if ! nm -D "$TEMP_DIR/nxd.so" | grep -q 'tree_sitter_nxd$'; then
    echo "ERROR: Compiled parser is missing tree_sitter_nxd."
    exit 1
fi

echo "NXD parser compiled successfully."

# Prepare user directories
mkdir -p \
    "$HELIX_RUNTIME/grammars" \
    "$HELIX_RUNTIME/queries/nxd"

# Back up existing configuration
if [[ -f "$LANGUAGES_FILE" ]]; then
    BACKUP="$LANGUAGES_FILE.backup.$(date +%Y%m%d%H%M%S)"
    cp "$LANGUAGES_FILE" "$BACKUP"
    echo "Configuration backup: $BACKUP"
fi

# Install parser and queries
cp "$TEMP_DIR/nxd.so" "$HELIX_RUNTIME/grammars/nxd.so"

cp "$HELIX_FILES/queries/nxd/"*.scm \
   "$HELIX_RUNTIME/queries/nxd/"

# Generate NXD configuration from template
NXD_CONFIG="$TEMP_DIR/nxd-languages.toml"

sed \
    -e "s|__NXD_GRAMMAR_PATH__|$GRAMMAR|g" \
    -e "s|__NXD_LSP_PATH__|$NXD_LSP|g" \
    "$HELIX_FILES/languages.toml" > "$NXD_CONFIG"

# Preserve existing language configuration
if [[ -f "$LANGUAGES_FILE" ]]; then
    if grep -q 'name = "nxd"' "$LANGUAGES_FILE"; then
        echo
        echo "NXD is already registered in languages.toml."
        echo "Existing configuration was preserved."
        echo "Review the generated configuration at:"
        echo "$NXD_CONFIG"
    else
        printf '\n' >> "$LANGUAGES_FILE"
        cat "$NXD_CONFIG" >> "$LANGUAGES_FILE"
    fi
else
    cp "$NXD_CONFIG" "$LANGUAGES_FILE"
fi

echo
echo "NXD Helix files installed."
echo
hx --health nxd