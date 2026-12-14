# NXD Language Support for Sublime Text

This directory provides syntax highlighting and Language Server
Protocol (LSP) configuration for the NXD programming language.

## Requirements

- Sublime Text 4
- Package Control
- Sublime Text LSP package
- nxdlang_lsp executable

Supported language-server binaries:
- Linux x86_64
- Windows x86_64

## Installation

### 1. Install the NXD language server

Download the appropriate executable from:

https://github.com/GTS-AppliedTech/nxdlang_lsp/releases/tag/v0.1.0

Extract the archive and install the executable somewhere on
your system's PATH.

For Linux, a typical location is:

~/.local/bin/nxdlang_lsp

For Windows, add the directory containing nxdlang_lsp.exe
to your user PATH environment variable.

Restart Sublime Text after updating PATH.

### 2. Install the LSP package

In Sublime Text:

1. Open the Command Palette with Ctrl+Shift+P.
2. Select Package Control: Install Package.
3. Search for LSP.
4. Install the package named LSP.

### 3. Install NXD syntax highlighting

Copy:

NXD.sublime-syntax

Into Sublime Text's Packages/User directory.

Windows:
%APPDATA%\Sublime Text\Packages\User\

Linux:
~/.config/sublime-text/Packages/User/

Open an .nxd file and select NXD as its syntax if
Sublime Text does not recognize it automatically.

### 4. Configure the language server

Open:

Preferences > Package Settings > LSP > Server Configurations

Add the following entry inside the existing top-level
configuration object:

```json
"nxdlang_lsp": {
    "enabled": true,
    "command": ["nxdlang_lsp"],
    "selector": "source.nxd"
}
```

Alternatively, use the supplied
LanguageServers.sublime-settings file as a reference.

Do not overwrite existing language-server configurations.

### 5. Enable semantic highlighting

Open:

Preferences > Package Settings > LSP > Settings

In your user settings, add:

```json
"semantic_highlighting": true
```

Preserve any existing settings.

### 6. Open an NXD source file

Open a file ending in .nxd.

The LSP package should automatically start nxdlang_lsp
when the NXD syntax is active.

## Features

- NXD syntax highlighting
- Compiler-backed diagnostics
- Diagnostic hover
- Symbol hover
- Context-aware completion
- Semantic highlighting

## Troubleshooting

If the language server does not start:

1. Confirm that nxdlang_lsp is installed.
2. Confirm that its directory is included in PATH.
3. Confirm that the file syntax is NXD, not Plain Text.
4. Confirm that the LSP server configuration is enabled.
5. Open LSP: Toggle Log Panel to inspect communication.

The NXD language server must be able to communicate
through standard input and output.

## Architecture

The Sublime Text integration does not implement NXD
language semantics independently.

nxdlang_lsp provides editor-neutral language services.

nxd_language remains the authoritative compiler and
semantic analysis implementation.