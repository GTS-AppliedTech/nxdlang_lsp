# NXD Sublime Text Integration Installer
# Windows 11 x64 and i686

$ErrorActionPreference = "Stop"

$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path
$SourceDir = Join-Path $RepoRoot "editor-configs\sublime"

# Allow isolated installation testing.
if ($env:NXD_SUBLIME_USER_DIR) {
    $Dest = $env:NXD_SUBLIME_USER_DIR
}
else {
    $Dest = Join-Path $env:APPDATA "Sublime Text\Packages\User"
}

$SyntaxSource = Join-Path $SourceDir "NXD.sublime-syntax"
$SyntaxDest = Join-Path $Dest "NXD.sublime-syntax"

$ServersPath = Join-Path $Dest "LanguageServers.sublime-settings"
$SettingsPath = Join-Path $Dest "LSP.sublime-settings"

Write-Host "======================================"
Write-Host "NXD Sublime Text Integration Installer"
Write-Host "Windows"
Write-Host "======================================"

# Verify language server
if (-not (Get-Command nxdlang_lsp.exe -ErrorAction SilentlyContinue)) {
    throw "nxdlang_lsp.exe is not available on PATH."
}

# Verify syntax source
if (-not (Test-Path $SyntaxSource)) {
    throw "Missing NXD syntax definition."
}

function Read-Settings {
    param([string]$Path)

    if (-not (Test-Path $Path)) {
        return [pscustomobject]@{}
    }

    try {
        $Data = Get-Content $Path -Raw | ConvertFrom-Json

        if ($null -eq $Data -or $Data -isnot [pscustomobject]) {
            throw "Expected a JSON object."
        }

        return $Data
    }
    catch {
        throw "Cannot safely parse $Path. $($_.Exception.Message)"
    }
}

function Save-Settings {
    param(
        [string]$Path,
        [object]$Data
    )

    $Content = $Data | ConvertTo-Json -Depth 20

    if (Test-Path $Path) {
        $Backup = "$Path.bak"

        if (-not (Test-Path $Backup)) {
            Copy-Item $Path $Backup
        }
    }

    $TempFile = Join-Path (
        Split-Path $Path
    ) (".nxd-" + [guid]::NewGuid() + ".tmp")

    try {
        [System.IO.File]::WriteAllText(
            $TempFile,
            $Content + [Environment]::NewLine,
            [System.Text.UTF8Encoding]::new($false)
        )

        Move-Item $TempFile $Path -Force
    }
    finally {
        if (Test-Path $TempFile) {
            Remove-Item $TempFile -Force
        }
    }
}

# Load configurations before writing anything
$Servers = Read-Settings $ServersPath
$Settings = Read-Settings $SettingsPath

$NXDConfig = [pscustomobject]@{
    enabled  = $true
    command  = @("nxdlang_lsp")
    selector = "source.nxd"
}

# Check existing portable configuration
$Existing = $Servers.PSObject.Properties["nxdlang_lsp"]

if ($Existing) {
    $Current = $Existing.Value | ConvertTo-Json -Compress -Depth 20
    $Expected = $NXDConfig | ConvertTo-Json -Compress -Depth 20

    if ($Current -ne $Expected) {
        throw "Existing nxdlang_lsp configuration differs."
    }
}

# Check for legacy NXD clients
$Clients = $Settings.PSObject.Properties["clients"]

if ($Clients -and $Clients.Value) {
    $Legacy = $Clients.Value.PSObject.Properties["nxd"]

    if ($Legacy -and $Legacy.Value.enabled -eq $true) {
        throw "Legacy NXD client is enabled. Disable it first."
    }
}

# Protect existing syntax definitions
if (Test-Path $SyntaxDest) {
    $SourceHash = (Get-FileHash $SyntaxSource -Algorithm SHA256).Hash
    $DestHash = (Get-FileHash $SyntaxDest -Algorithm SHA256).Hash

    if ($SourceHash -ne $DestHash) {
        throw "Existing NXD syntax definition differs."
    }
}

# All validation passed
New-Item -ItemType Directory -Force -Path $Dest | Out-Null

# Configure LSP
if (-not $Existing) {
    $Servers | Add-Member -NotePropertyName "nxdlang_lsp" `
        -NotePropertyValue $NXDConfig

    Save-Settings $ServersPath $Servers
    Write-Host "Configured: nxdlang_lsp"
}
else {
    Write-Host "Already configured: nxdlang_lsp"
}

# Enable semantic highlighting
if ($Settings.semantic_highlighting -ne $true) {
    $Settings | Add-Member `
        -NotePropertyName "semantic_highlighting" `
        -NotePropertyValue $true -Force

    Save-Settings $SettingsPath $Settings
    Write-Host "Enabled semantic highlighting"
}
else {
    Write-Host "Semantic highlighting already enabled"
}

# Install syntax
if (-not (Test-Path $SyntaxDest)) {
    Copy-Item $SyntaxSource $SyntaxDest
    Write-Host "Installed: NXD.sublime-syntax"
}
else {
    Write-Host "Already installed: NXD.sublime-syntax"
}

Write-Host ""
Write-Host "NXD Sublime Text integration ready."
Write-Host "Configuration directory: $Dest"
