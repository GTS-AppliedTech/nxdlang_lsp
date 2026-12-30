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

Compatibility is recorded separately for binary execution,
LSP communication, and editor integration.

A successful binary launch does not automatically establish
complete editor compatibility.

## Binary Platform Compatibility

The following binary targets are currently distributed.

| Operating System | Architecture | Toolchain | Status |
|------------------|--------------|-----------|--------|
| Linux | x86_64 | GNU | ✅ |
| Linux | ARM64 | GNU | ⬜ |
| Linux | i686 | GNU | ⬜ |
| Linux | x86_64 | musl | ✅ |
| Linux | ARM64 | musl | ⬜ |
| Linux | i686 | musl | ✅ |
| Windows | x86_64 | MSVC | ✅ |
| Windows | i686 | MSVC | ⬜ |
| Windows | x86_64 | GNU | ⬜ |
| Windows | i686 | GNU | ⬜ |

The Linux musl binaries are statically linked.

All three musl targets were successfully cross-compiled on
Fedora 44 and verified to contain no dynamic shared-library
dependencies.

Runtime verification has been completed for x86_64 and i686
musl binaries on the environments documented below.

ARM64 musl has passed compilation and static-link verification,
but runtime compatibility remains untested.

### Verification Requirements

A platform is considered verified when:

1. The LSP binary launches successfully.
2. The server completes LSP initialization.
3. An editor establishes a connection.
4. NXD diagnostics are received.
5. Completion requests work.
6. The server shuts down cleanly.

Successful compilation alone does not qualify as verification.

Limited execution or protocol-level tests are recorded separately
when full editor verification has not been completed.

## Editor Compatibility

The following editors have been used or investigated during
NXD development.

| Editor | Linux x86_64 | Windows x86_64 MSVC | Notes |
|--------|--------------|---------------------|-------|
| Visual Studio Code | ✅ | ✅ | Official NXD extension |
| Neovim | ✅ | ✅ | Version-dependent LSP integration |
| Sublime Text | ✅ | ✅ | LSP integration |
| Zed | ✅ | ⬜ | LSP integration |
| Helix | ✅ | ⬜ | LSP integration |
| Pulsar | ✅ | ⬜ | LSP integration |
| Lapce | ⚠️ | ⬜ | Experimental integration |

Editor compatibility varies by editor version, operating system,
architecture, and LSP binary.

A verified editor on one Linux distribution does not establish
compatibility across every Linux distribution.

## Maintainer Verification History

The following integrations have been tested directly by the
NXD maintainer.

Results are specific to the operating system, architecture,
editor, and LSP version recorded in the verification tables.

Successful verification of one version does not automatically
establish compatibility with subsequent releases.

### Verified Editor Integrations

| Editor | Operating System | Architecture / Toolchain | LSP Versions | Status |
|--------|------------------|--------------------------|--------------|--------|
| Sublime Text | Ubuntu Linux | x86_64 GNU | v0.1.0, v0.2.0 | ✅ |
| Sublime Text | Ubuntu Linux | x86_64 musl | v0.2.0 | ✅ |
| Sublime Text | Ubuntu Linux | i686 musl | v0.2.0 | ✅ |
| Sublime Text | Windows | x86_64 MSVC | v0.1.0 | ✅ |
| Visual Studio Code | Linux Mint 22.3 Zena | x86_64 GNU | v0.2.0 | ✅ |
| Helix | Fedora Linux | x86_64 GNU | v0.1.0, v0.2.0 | ✅ |
| Pulsar | Fedora Linux | x86_64 GNU | v0.1.0, v0.2.0 | ✅ |
| Zed | Fedora Linux | x86_64 GNU | v0.1.0, v0.2.0 | ✅ |
| Neovim | Fedora Linux | x86_64 GNU | v0.1.0, v0.2.0 | ✅ |
| Neovim | Windows | x86_64 MSVC | v0.1.0 | ✅ |

### Linux Mint Zena: VS Code Integration

**Environment**

- Operating system: Linux Mint 22.3 Zena
- Architecture: x86_64
- Hardware: Intel Core 2 Duo E8335
- Memory: 4 GB
- Editor: Visual Studio Code
- NXD extension: v0.4.1
- Language server: v0.2.0
- Binary target: x86_64-unknown-linux-gnu

**Verified Features**

- NXD file recognition
- Source file icons
- Syntax highlighting
- Semantic highlighting
- Compiler diagnostics
- Symbol hover
- Code completion
- Bundled language-server execution

The extension successfully launched its bundled language server
without requiring a separate NXD repository clone or compiler
installation.

The language-server process was confirmed running from the
installed VS Code extension directory.

### Linux musl: Maintainer Verification

The following tests used statically linked musl binaries
produced on Fedora 44.

| Binary | Test Environment | Verification | Status |
|--------|------------------|--------------|--------|
| x86_64 musl | Fedora 44 x86_64 | Native execution | ✅ |
| x86_64 musl | Ubuntu Linux | LSP communication and Sublime Text integration | ✅ |
| i686 musl | Fedora 44 x86_64 | Execution and LSP response | ⚠️ |
| i686 musl | Ubuntu Linux | LSP communication and Sublime Text integration | ✅ |
| ARM64 musl | Not tested | Compilation and static linking only | ⬜ |

#### x86_64 musl

The x86_64 musl binary was successfully executed on Fedora 44
and Ubuntu Linux.

On Ubuntu, the language server successfully responded to
an LSP initialization request.

Sublime Text integration was subsequently tested.

Verified functionality included:

- Compiler diagnostics
- Symbol hover
- Code completion
- Semantic highlighting

#### i686 musl

The i686 musl binary successfully executed on Fedora 44
and Ubuntu Linux, both running x86_64 operating systems.

Both environments received an LSP response header following
an initialization request.

On Ubuntu, the binary was additionally tested through
Sublime Text.

Verified functionality included:

- Compiler diagnostics
- Symbol hover
- Code completion
- Semantic highlighting

These tests demonstrate successful execution of the 32-bit
binary on compatible 64-bit Linux systems.

They do not establish compatibility with a native 32-bit
Linux installation.

#### ARM64 musl

The ARM64 musl binary successfully compiled and passed
static-link verification.

No native ARM64 runtime or editor integration test has
yet been recorded.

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

## Partial Editor Compatibility

This section records environments where some NXD functionality
has been verified but full editor compatibility has not been
established.

### Neovim 0.9.5: Linux Mint Zena

**Status: ⚠️ Partial**

#### Environment

| Component | Details |
|-----------|---------|
| Operating system | Linux Mint 22.3 Zena |
| Architecture | x86_64 |
| Hardware | Intel Core 2 Duo E8335 |
| Editor | Neovim 0.9.5 |
| Language server | nxdlang_lsp v0.2.0 |
| Binary target | x86_64-unknown-linux-gnu |
| Configuration | Manual LSP configuration using vim.lsp.start() |

#### Compatibility Results

| Feature | Status |
|---------|--------|
| LSP connection | ✅ Working |
| Compiler diagnostics | ✅ Working |
| Symbol hover | ✅ Working |
| Basic syntax highlighting | ✅ Working |
| Completion suggestions | ⚠️ Partial |
| Completion insertion | ❌ Incorrect behavior |
| Scope-aware completion | ⚠️ Not established |
| Semantic token highlighting | ⬜ Not verified |

#### Observed Completion Limitations

Completion requests return suggestions, but insertion and
replacement behavior is incorrect.

Observed issues include:

- Suggestions appearing without appropriate scope filtering.
- Unexpected cursor movement to column 0.
- Existing line content being replaced or deleted.
- Previously inserted completion text disappearing during editing.

These behaviors were observed using Neovim 0.9.5's built-in
completion handling.

The source of the issues has not been isolated between
the Neovim client and the completion responses returned
by nxdlang_lsp.

#### Support Status

Neovim 0.9.5 demonstrates partial compatibility through
manual LSP configuration.

The official NXD Neovim integration requires Neovim 0.11
or newer and uses the newer Neovim LSP configuration API.

The official installer has not been validated against
Neovim 0.9.5.

This partial result does not change the minimum supported
Neovim version.

Future testing with Neovim 0.11+ will be documented separately.

## Community Testing

Community contributions are welcome.

Testing is especially valuable on:

- Linux ARM64 GNU
- Linux ARM64 musl
- Native Linux i686 installations
- Alpine Linux and other musl-based distributions
- Older GNU/Linux distributions
- Windows i686
- Windows GNU targets
- Editors running on Windows
- macOS Intel (no current binary - future planned)
- macOS Apple Silicon (no current binary - future planed)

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
- [ ] Hover works
- [ ] Semantic highlighting works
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
7. Execution-only and protocol-level tests must be distinguished
   from full editor integration verification.
8. Compatibility with a 32-bit executable on a 64-bit operating
   system does not establish native 32-bit operating-system support.

## Related Repositories

- `nxd_language`: Compiler and language semantics
- `nxdlang_lsp`: Language Server Protocol implementation
- NXD VS Code extension: VS Code integration

## Maintenance

This compatibility matrix is updated as additional environments
are tested.

Reports from contributors are welcome, including successful
tests that reveal no problems.
