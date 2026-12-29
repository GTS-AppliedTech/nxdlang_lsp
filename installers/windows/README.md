# NXD Language Server: Windows Installation

Automated installation scripts for the NXD Language Server
and its editor integrations on Windows.

## Supported Platforms

The NXD Language Server provides Windows binaries for:

- x86_64 MSVC
- x86_64 GNU
- i686 MSVC
- i686 GNU

The installer automatically selects the native architecture
and defaults to MSVC.

Architecture and toolchain overrides are available.

Native runtime verification currently covers Windows 11
x86_64 MSVC. Other targets are available for community testing.

See the [NXD Compatibility Matrix](../../docs/COMPATIBILITY.md)
for verified platform and editor combinations.


## Requirements

- Windows with a supported x86_64 or i686 architecture
- PowerShell
- nxdlang_lsp repository with release assets
- Neovim or Sublime Text, depending on your editor
- Sublime Text LSP package (for Sublime users)

## 1. Install the NXD Language Server

From the repository root:

```powershell
.\installers\windows\lsp.ps1
```

The installer:

1. Detects the native Windows architecture.
2. Locates the Windows release archive.
3. Verifies its SHA-256 checksum.
4. Backs up an existing executable.
5. Installs nxdlang_lsp.exe into:

```text
%USERPROFILE%\.local\bin\
```

The installer requires `release/SHA256SUMS` and the archive
corresponding to the selected architecture and toolchain.

| Architecture | Toolchain | Release archive |
|---|---|---|
| x86_64 | MSVC | `nxdlang_lsp-windows-x86_64_msvc.zip` |
| x86_64 | GNU | `nxdlang_lsp-windows-x86_64_gnu.zip` |
| i686 | MSVC | `nxdlang_lsp-i686-windows-msvc.zip` |
| i686 | GNU | `nxdlang_lsp-i686-windows-gnu.zip` |

Automatic downloads are not yet supported.

### Configure PATH

If the installer reports that the directory is missing
from PATH, add:

```text
%USERPROFILE%\.local\bin
```

to your Windows user PATH environment variable.

Restart your terminal and editor afterward.

Verify installation:

```powershell
Get-Command nxdlang_lsp.exe
```
### Architecture and Toolchain Selection

Default installation:

```powershell
.\installers\windows\lsp.ps1
```
```powershell
.\installers\windows\lsp.ps1 -Toolchain GNU
```
```powershell
.\installers\windows\lsp.ps1 -Architecture i686
```
```powershell
.\installers\windows\lsp.ps1 -Architecture i686 -Toolchain GNU
```

## 2. Install Sublime Text Integration

First, install the LSP package through Sublime Text's
Package Control.

Then run:

```powershell
.\installers\windows\sublime.ps1
```

The installer:

- Installs NXD.sublime-syntax.
- Configures the portable nxdlang_lsp client.
- Enables semantic highlighting.
- Preserves unrelated settings.
- Creates backups before modifying existing settings.
- Rejects conflicting NXD configurations.

### Verify Sublime Text

Open an .nxd file.

Confirm the syntax is NXD.

Run:

```text
LSP: Troubleshoot Server
```

The active server should be:

```text
nxdlang_lsp
```

## 3. Install Neovim Integration

Run:

```powershell
.\installers\windows\neovim.ps1
```

The installer creates:

```text
%LOCALAPPDATA%\nvim\
├── lsp\
│   └── nxdlang_lsp.lua
├── syntax\
│   └── nxd.vim
└── plugin\
    └── nxd.lua
```

The integration automatically:

- Registers .nxd files.
- Enables the NXD language server.
- Provides basic NXD syntax highlighting.

Existing init.lua configurations are preserved.

The installer is safe to run repeatedly when the
installed configuration files are unchanged.

If an existing file differs, installation stops rather
than overwriting customized settings.

### Verify Neovim

Open an NXD file:

```powershell
nvim example.nxd
```

Inside Neovim, run:

```vim
:checkhealth vim.lsp
```

Confirm that nxdlang_lsp is attached.

## 4. Install Only What You Need

The NXD Language Server is editor-neutral.

Sublime Text users do not need Neovim.

Neovim users do not need Sublime Text.

Developers using both editors install the standalone
language server once and configure each editor separately.

## 5. Troubleshooting

### Language server not found

Run:

```powershell
Get-Command nxdlang_lsp.exe
```

If the executable isn't found, check the user PATH.

### Existing configuration differs

The installers refuse to overwrite customized NXD
configuration files.

Review the existing configuration before changing it.

### Sublime Text configuration errors

The Sublime installer uses PowerShell's JSON parser.

Malformed settings files will cause installation to stop.

Existing settings may be reformatted when updated.

### Duplicate language-server clients

Ensure only one NXD LSP client is active for each file.

### PowerShell execution policy

If PowerShell blocks script execution, review your
system's execution policy.

Do not disable security protections globally just to
run the installer.

## 6. Manual Installation

Manual configuration files and instructions are available in:

- editor-configs/sublime/
- editor-configs/neovim/

## 7. Current Limitations

- Native installation has only been verified on Windows x86_64 MSVC.
- i686 and Windows GNU targets require additional community validation.
- Automatic release downloads are not implemented.
- PATH must currently be configured separately.
- Uninstall commands are not implemented.
- Full rollback across multiple file writes is not implemented.
- Neovim minimum-version enforcement is not yet implemented.

## Architecture

nxd_language provides compiler semantics and diagnostics.

nxdlang_lsp provides editor-neutral language services.

The editor integrations configure communication with the
language server without duplicating compiler functionality.