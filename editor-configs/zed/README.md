# NXD Language Support for Zed

Manual installation and configuration of the NXD programming
language integration for Zed.

## Supported Platforms

- Fedora Linux x86_64
- Ubuntu Linux x86_64

Validated on:
- Fedora 44
- Zed 1.33.0

Ubuntu support is intended but has not yet been verified.

## Features

The NXD Zed extension provides:

- Tree-sitter syntax highlighting
- Function and keyword recognition
- Bracket matching
- Document outline support
- LSP error diagnostics
- Hover information
- Code completion

## Requirements

- Zed 1.33.0 or compatible version
- NXD Language Server (`nxdlang_lsp`)
- Rustup-managed Rust toolchain
- Rust target: `wasm32-wasip2`
- Local `nxdlang_lsp` repository

The Zed development extension requires Rustup for compilation.

A system-installed Rust compiler may coexist with Rustup.
The existing system compiler does not need to be replaced.

## Installation

### 1. Install the NXD Language Server

From the nxdlang_lsp repository root:

```bash
bash installers/linux/lsp.sh
```

Verify installation:

```bash
command -v nxdlang_lsp
```

Expected location:

```text
~/.local/bin/nxdlang_lsp
```

Ensure ~/.local/bin is included in PATH.

### 2. Verify Rustup

The Zed development extension requires a Rustup-managed
Rust toolchain with the wasm32-wasip2 target.

Check Rustup:

```bash
~/.cargo/bin/rustup show
```

Check installed targets:

```bash
~/.cargo/bin/rustup target list --installed
```

If wasm32-wasip2 is missing, install it:

```bash
~/.cargo/bin/rustup target add wasm32-wasip2
```

Do not replace an existing system Rust installation.

### 3. Launch Zed with Rustup

From the repository root:

```bash
PATH="$HOME/.cargo/bin:$PATH" zed .
```

This prioritizes Rustup for the Zed process without
changing the system-wide Rust configuration.

### 4. Install the NXD Development Extension

In Zed:

1. Open the command palette with Ctrl+Shift+P.
2. Run "zed: install dev extension".
3. Select the following directory:

   ~/Projects/nxdlang_lsp/editors/zed

   Replace the path with your actual repository location.

4. Wait for extension and Tree-sitter compilation to finish.

Zed should report successful installation.

### 5. Restart Zed Normally

Close the development installation window.

Reopen Zed normally and open an NXD source file.

The Rustup-specific PATH is needed for extension
compilation, not ordinary editing.

## Verification

Open an .nxd file and confirm:

- NXD is recognized as the language.
- Syntax highlighting is active.
- Function declarations are highlighted.
- Standalone PIPE expressions are recognized.
- Error diagnostics appear.
- Hover information works.
- Code completion works.

The integration was validated on Fedora 44 using
Zed 1.33.0 and the NXD Tree-sitter grammar with
112 passing corpus tests.

## Troubleshooting

### Rust Extension Compilation Fails

If Zed reports that wasm32-wasip2 is unavailable,
verify Rustup and the installed target.

Launch Zed with:

```bash
PATH="$HOME/.cargo/bin:$PATH" zed --foreground .
```

This enables foreground debugging output.

### Syntax Highlighting Works but LSP Features Are Missing

Verify the language server:

```bash
command -v nxdlang_lsp
```

Close the development/debugging Zed session and
reopen Zed normally.

Confirm that diagnostics, hover, and completion return.

### Extension Logs

In Zed, run:

```text
zed: open log
```

Inspect extension compilation and language server
startup messages.

## Development Notes

The authoritative Zed extension source is located at:

```text
editors/zed/
```

The Tree-sitter grammar is maintained at:

```text
grammars/tree-sitter-nxd/
```

Zed retrieves the grammar from the repository revision
specified in editors/zed/extension.toml.

Changes to the local grammar do not automatically
update the grammar used by Zed.