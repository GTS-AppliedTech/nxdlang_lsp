# NXD Language Server: Linux Installation

Automated installation scripts for the NXD Language Server
and its editor integrations on Linux.

## Supported Platforms

- Fedora Linux x86_64
- Ubuntu Linux x86_64

The standalone language server has been tested on Fedora 44
and Ubuntu 24.04.5 LTS.

## Requirements

- Linux x86_64
- Bash
- Python 3 (required by the Sublime Text installer)
- The nxdlang_lsp repository with release assets
- Neovim 0.11+ or Sublime Text 4, depending on your editor

## 1. Install the NXD Language Server

From the repository root:

```bash
bash installers/linux/lsp.sh
```

The installer:

1. Checks the operating system and architecture.
2. Locates the Linux release archive.
3. Verifies the SHA-256 checksum.
4. Backs up an existing executable, if present.
5. Installs the executable into ~/.local/bin.
6. Checks whether nxdlang_lsp is available on PATH.

Verify installation:

```bash
command -v nxdlang_lsp
```

Expected location:

```text
~/.local/bin/nxdlang_lsp
```

The installer currently requires:

- release/nxdlang_lsp-linux-x86_64.tar.gz
- release/SHA256SUMS

Automatic downloads are not yet supported.

## 2. Install Neovim Integration

Neovim users should run:

```bash
bash installers/linux/neovim.sh
```

The installer creates:

```text
~/.config/nvim/
├── lsp/
│   └── nxdlang_lsp.lua
├── syntax/
│   └── nxd.vim
└── plugin/
    └── nxd.lua
```

The integration automatically:

- Registers .nxd files.
- Enables the NXD language server.
- Provides basic NXD syntax highlighting.

Existing init.lua settings are preserved.

The installer is safe to run repeatedly when installed
configuration files have not been modified.

If a destination file contains different content,
installation stops without overwriting that file.

### Verify Neovim

Open an NXD source file:

```bash
nvim example.nxd
```

Inside Neovim, run:

```vim
:checkhealth vim.lsp
```

Confirm that nxdlang_lsp is attached.

## 3. Install Sublime Text Integration

Sublime Text users must first install the LSP package
through Package Control.

Then run:

```bash
bash installers/linux/sublime.sh
```

The installer:

- Checks that Sublime Text is installed.
- Checks that nxdlang_lsp is available on PATH.
- Installs NXD.sublime-syntax.
- Configures the portable nxdlang_lsp client.
- Enables semantic highlighting.
- Preserves unrelated settings.
- Creates backups before modifying existing JSON files.

### Verify Sublime Text

Open an .nxd file.

Confirm the syntax is NXD rather than Plain Text.

Use:

```text
LSP: Troubleshoot Server
```

The active server should be:

```text
nxdlang_lsp
```

## 4. Install Only What You Need

The language server is editor-neutral.

Neovim users do not need Sublime Text.

Sublime Text users do not need Neovim.

Developers using both editors install the standalone
language server once, then run both editor installers.

## 5. Troubleshooting

### Language server not found

Check:

```bash
command -v nxdlang_lsp
```

Ensure ~/.local/bin is included in PATH.

Restart the editor after changing PATH.

### Existing configuration differs

The installers protect customized configuration files.

Review the reported conflict before modifying 