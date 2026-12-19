# NXD Language Support for Pulsar

This directory contains the NXD Tree-sitter language integration for the
Pulsar text editor.

The `language-nxd` package provides native NXD file recognition, syntax
highlighting, structural navigation, and code folding through Pulsar's
Tree-sitter infrastructure.

Language Server Protocol functionality is provided separately by
`pulsar-ide-nxd`.

## Verified Environment

The integration has been tested with:

- Fedora Linux 44 x86_64
- Pulsar 1.133.1
- NXD Tree-sitter grammar compiled to WebAssembly

Other operating systems and Pulsar versions have not yet been verified.

## Features

| Feature | Status |
|---------|--------|
| `.nxd` file recognition | Working |
| Tree-sitter WASM parser | Working |
| Syntax highlighting | Working, with limitations |
| Function symbol navigation | Working |
| Module symbol navigation | Working |
| Code folding | Partially working |
| LSP diagnostics | Provided by `pulsar-ide-nxd` |
| LSP hover | Provided by `pulsar-ide-nxd` |
| LSP completion | Provided by `pulsar-ide-nxd` |

## Package Structure

```text
editors/pulsar/
├── README.md
├── package.json
└── grammars/
    ├── modern-tree-sitter-nxd.cson
    └── tree-sitter-nxd/
        ├── tree-sitter-nxd.wasm
        └── queries/
            ├── highlights.scm
            ├── indents.scm
            ├── locals.scm
            ├── folds.scm
            └── tags.scm
```

## Tree-sitter Grammar

The authoritative NXD grammar is maintained in:

`grammars/tree-sitter-nxd/`

Pulsar uses a compiled WebAssembly version of that grammar.

The parser is packaged as:

`grammars/tree-sitter-nxd/tree-sitter-nxd.wasm`

Pulsar-specific query files are maintained separately to accommodate
Pulsar's syntax scope conventions.

Changes to these queries do not require changes to the authoritative
NXD grammar.

## Syntax Highlighting

The highlighting query uses Tree-sitter captures mapped to
TextMate-compatible syntax scopes.

Supported highlighting categories include:

- Language keywords
- Operators
- Function declarations and calls
- Built-in and user-defined types
- Numeric and string literals
- Variables and parameters
- Constants
- Structure fields and properties

Highlighting depends on the active Pulsar syntax theme.

Some identifiers may not yet receive distinct highlighting.

## Symbol Navigation

The `tags.scm` query provides function and module discovery through
Pulsar's Tree-sitter symbol provider.

Function and module navigation were verified using the file symbol
finder.

## Code Folding

The `folds.scm` query identifies foldable NXD syntax structures.

Code folding is partially functional.

Some folding operations may display unexpected inline content rather
than collapsing the entire function body as intended.

This does not modify the underlying source code.

## Manual Development Installation

From the repository root:

```bash
mkdir -p ~/.pulsar/packages

ln -s "$(pwd)/editors/pulsar" \
  ~/.pulsar/packages/language-nxd
```

Restart Pulsar after installation.

The symbolic link allows local changes to the package to be tested
without maintaining duplicate copies.

## Verification

Confirm that Pulsar recognizes the package:

```bash
pulsar --package list
```

Expected package:

```text
language-nxd@0.1.0
```

Open an NXD source file:

```bash
pulsar tests/LSP-test.nxd
```

Verify that:

1. Pulsar identifies the file as NXD.
2. Syntax highlighting is visible.
3. Function and module symbols appear in the file symbol finder.
4. Tree-sitter grammar loading produces no errors.

## Language Server Integration

The `language-nxd` package does not launch the NXD language server.

For diagnostics, hover information, and code completion, install the
separate `pulsar-ide-nxd` package.

See:

`editors/pulsar-ide-nxd/README.md`

## Known Limitations

- Syntax highlighting is functional but not yet comprehensive.
- Folding behavior requires further refinement.
- Cross-platform verification is pending.

## License

MIT License.

See the repository's root `LICENSE.md`.