# Changelog

All notable changes to the NXD Language Server project
will be documented in this file.

This project follows the principles of
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Added

- Integrated `nxd_language` as the compiler-backed source
  of parsing, semantic analysis, and diagnostics.
- Added Language Server Protocol support for NXD editors.
- Added NXD Tree-sitter grammar with syntax highlighting,
  indentation, local-scope, and text-object queries.
- Added Zed editor integration with Tree-sitter and LSP support.
- Added Helix editor integration with Tree-sitter and LSP support.
- Added Lapce Volt integration for the NXD language server.
- Added Linux installation scripts for supported editors.
- Added editor-specific documentation and configuration files.

### Improved

- Expanded Tree-sitter grammar coverage for NXD syntax.
- Improved function and parameter recognition.
- Improved editor syntax highlighting and structural navigation.
- Improved local-variable and parameter completion.
- Improved cross-editor LSP compatibility.

### Verified

- Zed integration on Fedora 44.
- Helix 25.07.1 integration on Fedora 44.
- Lapce 0.4.6 custom-build integration on Fedora 44.
- Helix Linux installer with existing and isolated fresh installations.

### Known Limitations

- Helix text-object selection may fail for the final function
  at end-of-file.
- Helix indentation can be inconsistent while constructing
  incomplete syntax blocks.
- Stock Lapce requires additional native-language support for
  complete NXD Tree-sitter integration.
- Cross-platform verification remains ongoing.
