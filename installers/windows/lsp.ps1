# NXD Language Server Installer
# Windows x86_64 and i686 (MSVC/GNU)

param(
    [ValidateSet("x86_64", "i686")]
    [string]$Architecture,

    [ValidateSet("MSVC", "GNU")]
    [string]$Toolchain = "MSVC"
)

$ErrorActionPreference = "Stop"

$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path
$ReleaseDir = Join-Path $RepoRoot "release"

# Detect native Windows architecture unless overridden
if (-not $Architecture) {
    if ([Environment]::Is64BitOperatingSystem) {
        $Architecture = "x86_64"
    }
    else {
        $Architecture = "i686"
    }
}

# Prevent incompatible architecture overrides
if ($Architecture -eq "x86_64" -and
    -not [Environment]::Is64BitOperatingSystem) {
    throw "Cannot install x86_64 binary on 32-bit Windows."
}

# Select the matching published release archive
switch ("$Architecture-$Toolchain") {
    "x86_64-MSVC" {
        $ArchiveName = "nxdlang_lsp-windows-x86_64_msvc.zip"
    }
    "x86_64-GNU" {
        $ArchiveName = "nxdlang_lsp-windows-x86_64_gnu.zip"
    }
    "i686-MSVC" {
        $ArchiveName = "nxdlang_lsp-i686-windows-msvc.zip"
    }
    "i686-GNU" {
        $ArchiveName = "nxdlang_lsp-i686-windows-gnu.zip"
    }
}

$Archive = Join-Path $ReleaseDir $ArchiveName
$ChecksumFile = Join-Path $ReleaseDir "SHA256SUMS"

$InstallDir = Join-Path $HOME ".local\bin"
$Binary = Join-Path $InstallDir "nxdlang_lsp.exe"

Write-Host "======================================"
Write-Host "NXD Language Server Installer"
Write-Host "Windows $Architecture ($Toolchain)"
Write-Host "======================================"


# Verify release files
if (-not (Test-Path $Archive)) {
    throw "Missing release archive: $Archive"
}

if (-not (Test-Path $ChecksumFile)) {
    throw "Missing checksum file: $ChecksumFile"
}

# Verify SHA-256
Write-Host "Verifying SHA-256 checksum..."

$ChecksumLine = Get-Content $ChecksumFile |
    Where-Object {
        $_.Trim() -match "^[a-fA-F0-9]{64}\s+\*?$([regex]::Escape($ArchiveName))$"
    } |
    Select-Object -First 1

if (-not $ChecksumLine) {
    throw "Checksum entry not found."
}

$ExpectedHash = ($ChecksumLine -split '\s+')[0]
$ActualHash = (Get-FileHash $Archive -Algorithm SHA256).Hash

if ($ExpectedHash -ne $ActualHash) {
    throw "SHA-256 verification failed."
}

Write-Host "SHA-256 verification: OK"

# Prepare installation directory
New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null

# Preserve existing executable
if (Test-Path $Binary) {
    Copy-Item $Binary "$Binary.bak" -Force
    Write-Host "Existing executable backed up."
}

# Extract into temporary directory
$TempDir = Join-Path $env:TEMP ("nxd-lsp-" + [guid]::NewGuid())

try {
    New-Item -ItemType Directory -Path $TempDir | Out-Null

    Expand-Archive -Path $Archive -DestinationPath $TempDir

    $ExtractedBinary = Join-Path $TempDir "nxdlang_lsp.exe"

    if (-not (Test-Path $ExtractedBinary)) {
        throw "Executable missing from archive."
    }

    Copy-Item $ExtractedBinary $Binary -Force

    Write-Host "Installed: $Binary"
}
finally {
    if (Test-Path $TempDir) {
        Remove-Item $TempDir -Recurse -Force
    }
}

# Check whether executable is available on PATH
$PathEntries = $env:PATH -split ';'

if ($PathEntries -notcontains $InstallDir) {
    Write-Warning "$InstallDir is not on PATH."
    Write-Host "Add this directory to your user PATH:"
    Write-Host $InstallDir
}
else {
    Write-Host "PATH verification: OK"
}

Write-Host "Installation complete."