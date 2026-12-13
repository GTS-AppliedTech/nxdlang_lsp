# NXD Language Support for Neovim

This directory provides portable Neovim configuration files
for the NXD programming language.

## Requirements

- Neovim 0.11 or newer
- nxdlang_lsp executable
- Linux x86_64

## Installation

### 1. Install the language server

Download the Linux executable from the nxdlang_lsp
GitHub Releases page:

https://github.com/GTS-AppliedTech/nxdlang_lsp/releases

Extract the executable and install it somewhere on PATH.

For example:

```bash
mkdir -p ~/.local/bin

tar -xzf nxdlang_lsp-linux-x86_64.tar.gz

install -m 755 nxdlang_lsp ~/.local/bin/
```

Ensure `~/.local/bin` is included in your PATH.

### 2. Install the Neovim configuration

Copy the supplied files:

```bash
mkdir -p ~/.config/nvim/lsp
mkdir -p ~/.config/nvim/syntax

cp lsp/nxdlang_lsp.lua ~/.config/nvim/lsp/
cp syntax/nxd.vim ~/.config/nvim/syntax/
```

### 3. Enable NXD support

Add the following to your existing
`~/.config/nvim/init.lua`:

```lua
vim.filetype.add({
  extension = {
    nxd = "nxd",
  },
})

vim.lsp.enable("nxdlang_lsp")
```

### 4. Open an NXD file

```bash
nvim example.nxd
```

Neovim should automatically start the NXD language server.

## Features

- Compiler-backed diagnostics
- Symbol hover
- Context-aware completion
- Semantic highlighting
- NXD syntax highlighting

Some features may require additional Neovim
configuration or keybindings.

## Architecture

The language server is maintained independently
in nxdlang_lsp.

NXD language semantics and compiler diagnostics
remain in nxd_language.

The Neovim integration does not implement
language semantics independently.
