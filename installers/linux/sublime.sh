#!/usr/bin/env bash
set -euo pipefail

# NXD Sublime Text integration installer
# Linux x86_64

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
SOURCE="$REPO_ROOT/editor-configs/sublime"

DEST="${XDG_CONFIG_HOME:-$HOME/.config}/sublime-text/Packages/User"
SYNTAX="$DEST/NXD.sublime-syntax"
SERVERS="$DEST/LanguageServers.sublime-settings"
SETTINGS="$DEST/LSP.sublime-settings"

echo "======================================"
echo "NXD Sublime Text Integration Installer"
echo "======================================"

# Check prerequisites
if ! command -v subl >/dev/null 2>&1; then
    echo "ERROR: Sublime Text is not installed."
    exit 1
fi

if ! command -v nxdlang_lsp >/dev/null 2>&1; then
    echo "ERROR: Install nxdlang_lsp first."
    exit 1
fi

if [[ ! -f "$SOURCE/NXD.sublime-syntax" ]]; then
    echo "ERROR: NXD syntax definition missing."
    exit 1
fi

# Check existing syntax before modifying anything
if [[ -e "$SYNTAX" ]] &&
   ! cmp -s "$SOURCE/NXD.sublime-syntax" "$SYNTAX"; then
    echo "ERROR: Existing NXD syntax differs: $SYNTAX"
    exit 1
fi

mkdir -p "$DEST"

# Merge JSON settings without removing existing entries
python3 - "$SOURCE" "$DEST" <<'PY'
import json
import sys
import os
import tempfile
from pathlib import Path

source = Path(sys.argv[1])
dest = Path(sys.argv[2])

servers_path = dest / "LanguageServers.sublime-settings"
settings_path = dest / "LSP.sublime-settings"

nxd_config = {
    "enabled": True,
    "command": ["nxdlang_lsp"],
    "selector": "source.nxd"
}

def load_json(path):
    if not path.exists():
        return {}

    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except json.JSONDecodeError as e:
        raise ValueError(
            f"Cannot safely parse {path}: "
            f"line {e.lineno}, column {e.colno}: {e.msg}"
        ) from None

    if not isinstance(data, dict):
        raise ValueError(f"Expected JSON object: {path}")

    return data

def save_json(path, data):
    content = json.dumps(data, indent=4) + "\n"

    if path.exists():
        backup = path.with_name(path.name + ".bak")

        if not backup.exists():
            backup.write_bytes(path.read_bytes())

    fd, temp_path = tempfile.mkstemp(
        dir=path.parent,
        prefix=".nxd-",
        suffix=".tmp"
    )

    try:
        with os.fdopen(fd, "w", encoding="utf-8") as f:
            f.write(content)

        os.replace(temp_path, path)
    finally:
        if os.path.exists(temp_path):
            os.unlink(temp_path)

try:
    # Phase 1: Load everything before modifying files.
    servers = load_json(servers_path)
    settings = load_json(settings_path)

    # Phase 2: Validate existing configurations.
    existing = servers.get("nxdlang_lsp")

    if existing is not None and existing != nxd_config:
        raise ValueError(
            "Existing nxdlang_lsp configuration differs."
        )

    clients = settings.get("clients", {})

    if not isinstance(clients, dict):
        raise ValueError("Invalid LSP clients configuration.")

    legacy = clients.get("nxd")

    if isinstance(legacy, dict) and legacy.get("enabled"):
        raise ValueError(
            "Legacy NXD client is enabled. "
            "Disable it before installing."
        )

    # Phase 3: Prepare changes in memory.
    update_servers = existing is None
    update_settings = settings.get(
        "semantic_highlighting"
    ) is not True

    if update_servers:
        servers["nxdlang_lsp"] = nxd_config

    if update_settings:
        settings["semantic_highlighting"] = True

    # Phase 4: Write only after validation succeeds.
    if update_servers:
        save_json(servers_path, servers)
        print("Configured: nxdlang_lsp")
    else:
        print("Already configured: nxdlang_lsp")

    if update_settings:
        save_json(settings_path, settings)
        print("Enabled semantic highlighting")
    else:
        print("Semantic highlighting already enabled")

except (ValueError, OSError) as e:
    print(f"ERROR: {e}", file=sys.stderr)
    sys.exit(1)
PY

# Install syntax only if missing
if [[ ! -e "$SYNTAX" ]]; then
    install -m 644 "$SOURCE/NXD.sublime-syntax" "$SYNTAX"
    echo "Installed: NXD.sublime-syntax"
else
    echo "Already installed: NXD.sublime-syntax"
fi

echo
echo "NXD Sublime Text integration ready."
echo "Configuration directory: $DEST"