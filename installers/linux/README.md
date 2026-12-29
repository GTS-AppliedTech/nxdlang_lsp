# NXD Language Server: Linux Installation

Automated installation scripts for the NXD Language Server
and its editor integrations on Linux.

## Supported Platforms

The NXD Language Server provides Linux binaries for:

- x86_64
- ARM64 (aarch64)
- i686

Native runtime verification currently covers Linux x86_64.

The additional architectures are available for community testing.

See the [NXD Compatibility Matrix](../../docs/COMPATIBILITY.md)
for verified platform and editor combinations.

The standalone language server has been tested on Fedora 44
and Ubuntu 24.04.5 LTS.

## Requirements

- Linux on a supported LSP binary architecture
- Bash
- Python 3 (required by the Sublime Text installer)
- The nxdlang_lsp repository
- Linux release assets when installing the language server
  using installers/linux/lsp.sh
- Neovim 0.11+, Helix 25.07.1+, Sublime Text 4, Pulsar 1.133.1, or Zed 1.33+, depending on your editor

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

The installer requires `release/SHA256SUMS` and the archive
matching the current architecture:

| Architecture | Required archive |
|--------------|------------------|
| x86_64 | `release/nxdlang_lsp-linux-x86_64.tar.gz` |
| ARM64 | `release/nxdlang_lsp-aarch64-linux-gnu.tar.gz` |
| i686 | `release/nxdlang_lsp-i686-linux-gnu.tar.gz` |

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

## 4. Install Zed Integration

The NXD Zed extension provides:

- Tree-sitter syntax highlighting
- Function and keyword recognition
- Bracket matching
- Document outline support
- LSP diagnostics
- Hover information
- Code completion

### Requirements

- Zed 1.33 or compatible version
- Installed nxdlang_lsp executable
- Rustup-managed Rust toolchain
- wasm32-wasip2 Rust target

The system Rust compiler does not need to be replaced.

### Automated Environment Setup

From the repository root:

```bash
bash installers/linux/zed.sh
```

The setup script:

1. Verifies the Linux operating system.
2. Checks that Zed and nxdlang_lsp are installed.
3. Validates the extension source files.
4. Verifies Rustup and wasm32-wasip2.
5. Launches Zed with Rustup prioritized.

### Complete Extension Installation

In Zed:

1. Open the command palette with Ctrl+Shift+P.
2. Run `zed: install dev extension`.
3. Select the repository's `editors/zed` directory.
4. Wait for extension compilation to complete.
5. Close Zed and reopen it normally.

### Verify Zed

Open an `.nxd` file.

Confirm that:

- NXD syntax highlighting works.
- Function declarations are recognized.
- Error diagnostics appear.
- Hover information works.
- Code completion works.

For detailed manual installation instructions, see:

`editor-configs/zed/README.md`

### Notes

This script prepares the development-extension environment.

It does not automatically install the extension or modify
Zed's internal configuration directories.

The integration was validated on Fedora 44 using Zed 1.33.0.

Ubuntu verification is pending.


## 5. Install Helix Integration

The NXD Helix integration provides:

- Tree-sitter syntax highlighting
- Function and keyword recognition
- Structural text-object selection
- Tree-sitter-based indentation
- LSP diagnostics
- Hover information
- Code completion

### Requirements

- Helix 25.07.1 or compatible version
- Installed `nxdlang_lsp` executable
- GCC
- `nm` (GNU Binutils)
- NXD Tree-sitter grammar source

### Installation

From the repository root:

```bash
bash installers/linux/helix.sh
```

The installer:

1. Verifies the Linux operating system.
2. Checks required tools and NXD source files.
3. Locates the NXD language server.
4. Compiles the NXD Tree-sitter parser using GCC.
5. Installs the parser and queries into the user's Helix runtime.
6. Registers NXD in `languages.toml`.
7. Verifies the integration using `hx --health nxd`.

The installer does not modify system-managed Helix files
or replace the system Rust toolchain.

If NXD is already registered, the installer exits without
modifying the existing installation.

### Verify Helix

Run:

```bash
hx --health nxd
```

Confirm that Helix recognizes:

- `nxdlang_lsp`
- Tree-sitter parser
- Highlight queries
- Text-object queries
- Indentation queries

Open an NXD source file:

```bash
hx example.nxd
```

Verify syntax highlighting, diagnostics, hover, and completion.

### Known Limitations

- Function text-object selection may fail for the final
  function at EOF.
- Automatic indentation can be inconsistent while
  constructing incomplete blocks.
- The installer does not currently provide an update mode.

### Compatibility

The integration was verified on Fedora 44 using
Helix 25.07.1.

Ubuntu verification is pending.

For additional details, see:

`editors/helix/README.md`

## 6. Install Pulsar Integration

NXD supports Pulsar through two complementary packages:

- `language-nxd`: Tree-sitter syntax highlighting, language recognition,
  structural navigation, and code folding.
- `pulsar-ide-nxd`: Language Server Protocol integration for diagnostics,
  hover information, and code completion.

### Requirements

- Linux with a compatible Pulsar installation.
- Pulsar 1.133.1 or compatible version
- Node.js and npm
- Installed `nxdlang_lsp` executable
- The NXD Language Server repository

### Automated Installation

From the repository root:

```bash
bash installers/linux/pulsar.sh
```

The installer:

1. Verifies platform compatibility and prerequisites.
2. Checks the NXD language server executable.
3. Validates both Pulsar package directories.
4. Preserves existing package installations.
5. Installs LSP adapter dependencies using `npm ci`.
6. Links both packages into `~/.pulsar/packages/`.
7. Reports npm dependency security findings.
8. Displays instructions for installing additional UI packages.
9. Verifies package registration.

The installer uses symbolic links to the repository.

**Do not move or delete the repository after installation**, because
doing so would break those links.

The installer does not modify Pulsar's system installation.

### Additional UI Packages

For full LSP functionality, install:

```bash
pulsar --package install atom-ide-datatip linter linter-ui-default
```

These packages provide:

- Hover information
- Diagnostic reporting
- Diagnostic markers and messages

Pulsar's built-in `autocomplete-plus` package provides completion.

Restart Pulsar after installing the packages.

### Verify Installation

Run:

```bash
pulsar --package list
```

Confirm both packages are listed:

```text
language-nxd@0.1.0
pulsar-ide-nxd@0.1.0
```

Open an NXD source file:

```bash
pulsar example.nxd
```

Verify:

- NXD file recognition
- Syntax highlighting
- Function and module navigation
- LSP diagnostics
- Hover information
- Code completion

### Known Limitations

- Syntax highlighting is functional but not yet comprehensive.
- Code folding is partially functional and may display unexpected
  inline content.
- The LSP adapter currently resolves `nxdlang_lsp` through PATH.
- The installer does not automatically install third-party UI packages.
- Existing installations are preserved rather than automatically updated.

### Dependency Security

The Pulsar LSP adapter uses
`@savetheclocktower/atom-languageclient`.

During initial testing, its dependency tree reported eight npm
vulnerabilities:

- Six moderate severity
- Two high severity

Affected dependencies included `dompurify`, `marked`, `glob`,
and `minimatch`.

These findings have not yet been resolved.

The installer reports the current npm audit results but does not
automatically modify dependency versions.

Review:

```bash
cd editors/pulsar-ide-nxd
npm audit --omit=dev
```

### Compatibility

The integration was verified on Fedora 44 with Pulsar 1.133.1.

The Linux installer was tested against an existing installation
and in an isolated fresh-installation environment.

Ubuntu verification is pending.

For additional documentation, see:

- `editors/pulsar/README.md`
- `editors/pulsar-ide-nxd/README.md`


## 7. Install Only What You Need

The NXD Language Server is editor-neutral.

Neovim, Sublime Text, Zed, Pulsar, and Helix integrations can be installed
independently.

Install the standalone language server once:

```bash
bash installers/linux/lsp.sh
```

Then install only the editor integrations you use:

| Editor | Installer |
|--------|-----------|
| Neovim | `installers/linux/neovim.sh` |
| Sublime Text | `installers/linux/sublime.sh` |
| Zed | `installers/linux/zed.sh` |
| Helix | `installers/linux/helix.sh` |
| Pulsar | `installers/linux/pulsar.sh` |

The Zed installer prepares the development-extension
environment. Extension installation is completed through Zed.

Installing one editor integration does not require installing
the others.

## 8. Troubleshooting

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