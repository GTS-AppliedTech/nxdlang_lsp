# NXD Language Server Installer
# Windows x64

$ErrorActionPreference = "Stop"

$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path
$ReleaseDir = Join-Path $RepoRoot "release"

$Archive = Join-Path $ReleaseDir "nxdlang_lsp-windows-x86_64.zip"
$ChecksumFile = Join-Path $ReleaseDir "SHA256SUMS"

$InstallDir = Join-Path $HOME ".local\bin"
$Binary = Join-Path $InstallDir "nxdlang_lsp.exe"

Write-Host "======================================"
Write-Host "NXD Language Server Installer"
Write-Host "Windows x64"
Write-Host "======================================"

# Verify platform
if (-not [Environment]::Is64BitOperatingSystem -or
    $env:PROCESSOR_ARCHITECTURE -ne "AMD64") {
    throw "Unsupported platform. Windows x64 required."
}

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
    Where-Object { $_ -match "nxdlang_lsp-windows-x86_64.zip" } |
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