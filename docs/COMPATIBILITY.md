# NXD Language Server Compatibility

This document tracks platform, architecture, and editor compatibility
for the NXD Language Server (`nxdlang_lsp`).

NXD supports multiple operating systems, architectures, and editors.
However, binary availability does not guarantee runtime compatibility.

Community testing is encouraged to help expand verified coverage.

## Compatibility Status

| Status | Meaning |
|--------|---------|
| ✅ Maintainer Verified | Tested directly by the maintainer |
| 🟢 Community Verified | Successfully tested by a contributor |
| ⚠️ Partial | Some functionality works, but limitations exist |
| ❌ Failed | Confirmed compatibility problem |
| ⬜ Untested | No verified runtime test recorded |

## Binary Platform Compatibility

The following binary targets are currently distributed.

| Operating System | Architecture | Toolchain | Status |
|------------------|--------------|-----------|--------|
| Linux | x86_64 | GNU | ✅ |
| Linux | ARM64 | GNU | ⬜ |
| Linux | i686 | GNU | ⬜ |
| Windows | x86_64 | MSVC | ✅ |
| Windows | i686 | MSVC | ⬜ |
| Windows | x86_64 | GNU | ⬜ |
| Windows | i686 | GNU | ⬜ |

### Verification Requirements

A platform is considered verified when:

1. The LSP binary launches successfully.
2. The server completes LSP initialization.
3. An editor establishes a connection.
4. NXD diagnostics are received.
5. Completion requests work.
6. The server shuts down cleanly.

Successful compilation alone does not qualify as verification.

## Editor Compatibility

The following editors have been used or investigated during
NXD development.

| Editor | Linux x86_64 | Windows x86_64 MSVC | Notes |
|--------|--------------|---------------------|-------|
| Visual Studio Code | ✅ | ✅ | Official NXD extension |
| Neovim | ✅ | ✅ | LSP integration |
| Sublime Text | ✅ | ✅ | LSP integration |
| Zed | ✅ | ⬜ | LSP integration |
| Helix | ✅ | ⬜ | LSP integration |
| Pulsar | ✅ | ⬜ | LSP integration |
| Lapce | ⚠️ | ⬜ | Experimental integration |

## Maintainer Verification History

The following integrations have been tested directly by the
NXD maintainer.

Verification includes language server startup, diagnostics,
and completion.

Results are specific to the operating system, architecture,
editor, and LSP version recorded in the verification table below.

Successful verification of one version does not automatically
establish compatibility with subsequent releases.

### Verified Editor Integrations

| Editor | Operating System | Architecture / Toolchain | LSP Versions | Status |
|--------|------------------|--------------------------|--------------|--------|
| Sublime Text | Ubuntu Linux | x86_64 GNU | v0.1.0, v0.2.0 | ✅ |
| Sublime Text | Windows | x86_64 MSVC | v0.1.0 | ✅ |
| Helix | Fedora Linux | x86_64 GNU | v0.1.0, v0.2.0 | ✅ |
| Pulsar | Fedora Linux | x86_64 GNU | v0.1.0, v0.2.0 | ✅ |
| Zed | Fedora Linux | x86_64 GNU | v0.1.0, v0.2.0 | ✅ |
| Neovim | Fedora Linux | x86_64 GNU | v0.1.0, v0.2.0 | ✅ |
| Neovim | Windows | x86_64 MSVC | v0.1.0 | ✅ |

### Editor Verification Requirements

An editor integration is considered verified when:

- NXD files are recognized correctly.
- The language server starts successfully.
- Diagnostics appear in the editor.
- Completion requests work.
- Diagnostic ranges identify the correct source.
- The server remains stable during editing.

Individual features may be marked as partially functional
when appropriate.

## Community Testing

Community contributions are welcome.

Testing is especially valuable on:

- Linux ARM64
- Linux i686
- Windows i686
- Windows GNU targets
- Editors running on Windows

### Test Report Template

Please include:

**Environment**

- Operating system:
- OS version:
- CPU architecture:
- Editor:
- Editor version:
- NXD LSP version:
- LSP binary:
- Integration method:

**Results**

- [ ] Binary launches
- [ ] LSP initializes
- [ ] Editor connects
- [ ] NXD file recognition
- [ ] Diagnostics work
- [ ] Completion works
- [ ] Diagnostic ranges are accurate
- [ ] Clean shutdown

**Additional Information**

- Errors or warnings:
- Relevant logs:
- Reproduction steps:

## Compatibility Reporting Policy

1. Compatibility statuses must be supported by actual testing.
2. Cross-compilation does not establish runtime compatibility.
3. Community verification should identify the tested environment.
4. Confirmed failures should receive separate GitHub issues.
5. Compatibility entries should identify the LSP version tested.
6. Unverified combinations must remain marked as untested.

## Related Repositories

- `nxd_language`: Compiler and language semantics
- `nxdlang_lsp`: Language Server Protocol implementation
- NXD VS Code extension: VS Code integration

## Maintenance

This compatibility matrix is updated as additional environments
are tested.

Reports from contributors are welcome, including successful
tests that reveal no problems.