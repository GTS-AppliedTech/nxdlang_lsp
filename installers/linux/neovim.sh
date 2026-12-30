#!/usr/bin/env bash
set -euo pipefail

# NXD Neovim integration installer
# Requires Neovim 0.11+ and nxdlang_lsp on PATH.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
SOURCE="$REPO_ROOT/editor-configs/neovim"
DEST="${XDG_CONFIG_HOME:-$HOME/.config}/nvim"

echo "======================================"
echo "NXD Neovim Integration Installer"
echo "======================================"

# Check prerequisites
if ! command -v nvim >/dev/null 2>&1; then
    echo "ERROR: Neovim is not installed."
    exit 1
fi

# Require Neovim 0.11 or newer
if ! nvim --headless --clean \
    '+lua if vim.fn.has("nvim-0.11") == 0 then vim.cmd("cquit 1") end' \
    '+qa' >/dev/null 2>&1; then
    echo "ERROR: NXD integration requires Neovim 0.11 or newer."
    exit 1
fi

if ! command -v nxdlang_lsp >/dev/null 2>&1; then
    echo "ERROR: Install nxdlang_lsp first."
    exit 1
fi

# Check required source files
for file in lsp/nxdlang_lsp.lua syntax/nxd.vim; do
    if [[ ! -f "$SOURCE/$file" ]]; then
        echo "ERROR: Missing $SOURCE/$file"
        exit 1
    fi
done

# Define the automatic activation plugin
PLUGIN_CONTENT=$(cat <<'EOF'
-- NXD filetype registration and LSP activation

vim.filetype.add({
    extension = {
        nxd = "nxd",
    },
})

vim.lsp.enable("nxdlang_lsp")
EOF
)

# Check all destination files before making changes
for file in lsp/nxdlang_lsp.lua syntax/nxd.vim plugin/nxd.lua; do
    target="$DEST/$file"

    if [[ ! -e "$target" ]]; then
        continue
    fi

    if [[ "$file" == "plugin/nxd.lua" ]]; then
        if [[ "$(cat "$target")" != "$PLUGIN_CONTENT" ]]; then
            echo "ERROR: Existing configuration differs: $target"
            exit 1
        fi
    elif ! cmp -s "$SOURCE/$file" "$target"; then
        echo "ERROR: Existing configuration differs: $target"
        exit 1
    fi
done

# All existing files are safe to preserve
mkdir -p "$DEST/lsp" "$DEST/syntax" "$DEST/plugin"

for file in lsp/nxdlang_lsp.lua syntax/nxd.vim; do
    if [[ ! -e "$DEST/$file" ]]; then
        install -m 644 "$SOURCE/$file" "$DEST/$file"
        echo "Installed: $file"
    else
        echo "Already installed: $file"
    fi
done

if [[ ! -e "$DEST/plugin/nxd.lua" ]]; then
    printf '%s\n' "$PLUGIN_CONTENT" > "$DEST/plugin/nxd.lua"
    echo "Installed: plugin/nxd.lua"
else
    echo "Already installed: plugin/nxd.lua"
fi

echo
echo "NXD Neovim integration ready."
echo "Configuration directory: $DEST"
echo "Existing init.lua preserved."