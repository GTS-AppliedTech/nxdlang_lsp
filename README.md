# NXD Language Server

`nxdlang_lsp` is the editor-neutral Language Server Protocol (LSP) implementation for the NXD programming language.

It provides a standard interface between NXD language tooling and editors or IDEs that support LSP.

## Architecture

NXD language behavior remains owned by `nxd_language`.

`nxdlang_lsp` does not implement a second parser, semantic analyzer, or diagnostic system. Instead, it consumes `nxd_language` as a Rust library and exposes its capabilities through the Language Server Protocol.

## Tree-sitter Integration

NXD provides a dedicated Tree-sitter grammar for editors that support
incremental syntax parsing.

The grammar is maintained in:

`grammars/tree-sitter-nxd/`

It provides syntax-tree information used for:

- Syntax highlighting
- Structural text objects
- Indentation queries
- Editor-specific navigation features

Tree-sitter does not replace the NXD compiler or language server.

The compiler remains responsible for language semantics, while
`nxdlang_lsp` exposes semantic functionality through LSP.

### Verified Integrations

```text
| Editor | Tree-sitter | LSP | Status |
|---|---|---|---|
| Zed | Yes | Yes | Verified on Fedora 44 |
| Helix | Yes | Yes | Verified on Fedora 44 |
| Lapce | Yes | Yes | Verified custom build |
| Neovim | Not yet integrated | Yes | LSP working |
| Sublime Text | No | Yes | Working |
| VS Code | Separate syntax integration | Yes | Working |
```

```text
                     nxd_language
                          │
                          │ Rust library
                          ▼
                     nxdlang_lsp
                          │
                          │ Language Server Protocol
                          ▼
             ┌─────────────────────────┐
             │     Editor Clients      │
             ├─────────────────────────┤
             │ VS Code                 │
             │ Sublime Text            │
             │ Neovim                  │
             │ Zed                     │
             │ Lapce                   │
             │ Helix                   │
             └─────────────────────────┘
```

## Compatibility

See [Platform and Editor Compatibility](docs/COMPATIBILITY.md)
for verified platforms, supported editors, and community testing.