# NXD Language Support for Helix

This directory contains the Helix editor integration for NXD.

The integration uses:

- Tree-sitter for syntax highlighting, indentation, and structural text objects.
- `nxdlang_lsp` for diagnostics, hover information, and code completion.
- Helix's native language configuration system.

## Verified Environment

The integration was tested on:

- Fedora Linux 44
- Helix 25.07.1
- NXD Tree-sitter grammar from `grammars/tree-sitter-nxd`
- NXD language server from `nxdlang_lsp`

## Directory Structure

```text
editors/helix/
├── README.md
├── languages.toml
└── queries/
    └── nxd/
        ├── highlights.scm
        ├── indents.scm
        └── textobjects.scm
```

## Supported Features

| Feature | Status |
|---|---|
| NXD file recognition | Working |
| Tree-sitter syntax highlighting | Working |
| LSP diagnostics | Working |
| LSP hover | Working |
| Function completion | Working |
| Local-variable completion | Working |
| Parameter completion | Working |
| Function text objects | Working with known EOF limitation |
| Nested-block indentation | Working for complete blocks |

## Configuration

The `languages.toml` file is a portable template.

It contains two placeholders:

- `__NXD_GRAMMAR_PATH__`
- `__NXD_LSP_PATH__`

These must be replaced with absolute paths before the configuration can be used.

Do not copy the template directly into Helix's configuration directory without resolving these placeholders.

## Tree-sitter Grammar

The NXD grammar is maintained at:

```text
grammars/tree-sitter-nxd/
```

The grammar provides the parser used by Helix.

The query files in this directory are adapted for Helix's capture conventions.

In particular, Helix uses:

- `@function.around`
- `@function.inside`

These differ from the original grammar's `@function.outer` and `@function.inner` captures.

## Language Server

The integration uses the existing `nxdlang_lsp` executable.

The language server provides:

- Diagnostics
- Hover information
- Function completion
- Local-variable completion
- Parameter completion
- Symbol classification

The LSP is separate from Tree-sitter.

Tree-sitter provides structural parsing and highlighting, while the language server provides semantic analysis.

## Known Limitations

### Final Function at EOF

Function text-object selection may fail when the function is the final declaration in a file.

The standalone Tree-sitter parser successfully identifies the final function and its block captures in a clean test file.

The remaining issue appears related to Helix's handling of text-object selections at EOF.

### Indentation During Incomplete Blocks

Automatic indentation can be inconsistent while constructing incomplete NXD blocks.

Nested indentation was verified for a complete `IF` block.

### Editor Compatibility

The integration was verified with Helix 25.07.1.

Other Helix versions have not yet been tested.

## Installation

A Linux installation helper is planned at:

```text
installers/linux/helix.sh
```

Until that installer is completed, configuration must be performed manually.

The installer will be designed to preserve existing Helix settings and avoid modifying system-managed editor files.

## Development Notes

Changes to the Tree-sitter grammar should be tested independently before rebuilding the Helix parser.

Recommended verification:

```bash
cd grammars/tree-sitter-nxd
tree-sitter generate
tree-sitter test
```

Changes to Helix-specific queries should be tested in Helix without modifying the shared grammar queries unless necessary.