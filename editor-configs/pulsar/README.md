# NXD Manual Installation for Pulsar

This guide explains how to manually install NXD language support in
Pulsar without using the automated Linux installer.

## Verified Environment

- Fedora Linux 44 x86_64
- Pulsar 1.133.1
- NXD Language Server (`nxdlang_lsp`)

Other platforms and Pulsar versions have not yet been verified.

## Components

NXD uses two independent Pulsar packages:

| Package | Purpose |
|---------|---------|
| `language-nxd` | Tree-sitter syntax highlighting, symbols, and folding |
| `pulsar-ide-nxd` | LSP diagnostics, hover, and completion |

Both packages are maintained in the `nxdlang_lsp` repository.

## Requirements

- Pulsar 1.133.1 or compatible version
- Node.js and npm
- Installed `nxdlang_lsp`
- Local copy of the `nxdlang_lsp` repository

Verify the language server:

```bash
command -v nxdlang_lsp
```

The executable must be accessible through the PATH inherited by Pulsar.

## 1. Install the Tree-sitter Package

From the repository root:

```bash
mkdir -p ~/.pulsar/packages

ln -s "$(pwd)/editors/pulsar" \
  ~/.pulsar/packages/language-nxd
```

This links the NXD language package into Pulsar.

The package includes the compiled Tree-sitter WASM parser and
Pulsar-specific syntax queries.

## 2. Install the LSP Adapter

From the repository root:

```bash
cd editors/pulsar-ide-nxd
npm ci
cd ../..
```

Then link the adapter:

```bash
ln -s "$(pwd)/editors/pulsar-ide-nxd" \
  ~/.pulsar/packages/pulsar-ide-nxd
```

The adapter uses Pulsar's `AutoLanguageClient` to communicate with
`nxdlang_lsp` over standard LSP stdio.

## 3. Install Supporting UI Packages

Run:

```bash
pulsar --package install atom-ide-datatip linter linter-ui-default
```

These packages provide hover and diagnostic interfaces.

Pulsar includes `autocomplete-plus` for completion.

Restart Pulsar after installing the packages.

## 4. Verify Installation

List installed packages:

```bash
pulsar --package list
```

Confirm:

```text
language-nxd@0.1.0
pulsar-ide-nxd@0.1.0
```

Open an NXD file:

```bash
pulsar tests/LSP-test.nxd
```

Verify:

- NXD file recognition
- Syntax highlighting
- Function and module navigation
- Compiler-backed diagnostics
- Hover information
- Function, variable, and parameter completion

## 5. Troubleshooting

### NXD Not Recognized

Confirm the language package is installed:

```bash
ls -l ~/.pulsar/packages/language-nxd
```

Check that the symlink points to the correct repository directory.

### Language Server Not Starting

Verify:

```bash
command -v nxdlang_lsp
```

With an NXD file open:

```bash
pgrep -af nxdlang_lsp
```

A running process alone does not prove successful LSP communication.

Check Pulsar's developer console for activation errors.

### Hover Not Appearing

Confirm `atom-ide-datatip` is installed and enabled.

Restart Pulsar after installation.

### Diagnostics Not Appearing

Confirm both `linter` and `linter-ui-default` are installed and enabled.

### Completion Not Appearing

Press `Ctrl+Space` to request completion manually.

Confirm `autocomplete-plus` is enabled.

## 6. Known Limitations

- Syntax highlighting is functional but not yet comprehensive.
- Code folding is partially functional.
- Cross-platform compatibility remains unverified.
- The LSP adapter currently resolves `nxdlang_lsp` through PATH.
- The npm dependency tree contains unresolved security advisories.

## 7. Dependency Security

During initial testing, the LSP adapter's dependency tree reported:

- Six moderate-severity vulnerabilities
- Two high-severity vulnerabilities

Affected dependencies included `dompurify`, `marked`, `glob`,
and `minimatch`.

Review the current audit before installation:

```bash
cd editors/pulsar-ide-nxd
npm audit --omit=dev
```

These findings have not yet been resolved.

Do not assume the historical audit results remain current.

## 8. Installation Notes

The manual installation uses symbolic links.

Moving or deleting the repository will break those links.

Existing package installations should be reviewed before creating
new links. Do not overwrite customized Pulsar packages without
preserving them.

The integration does not modify Pulsar's system installation.

## Related Documentation

- `editors/pulsar/README.md`
- `editors/pulsar-ide-nxd/README.md`
- `installers/linux/README.md`

## License

MIT License.
