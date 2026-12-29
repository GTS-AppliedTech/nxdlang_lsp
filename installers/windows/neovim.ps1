# NXD Neovim Integration Installer
# Windows x86_64 and i686

$ErrorActionPreference = "Stop"

$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path
$SourceDir = Join-Path $RepoRoot "editor-configs\neovim"

# Allow isolated installation testing
if ($env:NXD_NVIM_CONFIG_DIR) {
    $Dest = $env:NXD_NVIM_CONFIG_DIR
}
else {
    $Dest = Join-Path $env:LOCALAPPDATA "nvim"
}

Write-Host "======================================"
Write-Host "NXD Neovim Integration Installer"
Write-Host "Windows"
Write-Host "======================================"

# Check prerequisites
if (-not (Get-Command nvim.exe -ErrorAction SilentlyContinue)) {
    throw "Neovim is not installed or is not on PATH."
}

if (-not (Get-Command nxdlang_lsp.exe -ErrorAction SilentlyContinue)) {
    throw "Install nxdlang_lsp first."
}

# Define configuration files
$Files = @(
    @{
        Source = Join-Path $SourceDir "lsp\nxdlang_lsp.lua"
        Target = Join-Path $Dest "lsp\nxdlang_lsp.lua"
    },
    @{
        Source = Join-Path $SourceDir "syntax\nxd.vim"
        Target = Join-Path $Dest "syntax\nxd.vim"
    }
)

$PluginPath = Join-Path $Dest "plugin\nxd.lua"

$PluginContent = @'
-- NXD filetype registration and LSP activation

vim.filetype.add({
    extension = {
        nxd = "nxd",
    },
})

vim.lsp.enable("nxdlang_lsp")
'@

# Validate source files and existing configurations
foreach ($File in $Files) {
    if (-not (Test-Path $File.Source)) {
        throw "Missing source file: $($File.Source)"
    }

    if (Test-Path $File.Target) {
        $SourceHash = (Get-FileHash $File.Source -Algorithm SHA256).Hash
        $TargetHash = (Get-FileHash $File.Target -Algorithm SHA256).Hash

        if ($SourceHash -ne $TargetHash) {
            throw "Existing configuration differs: $($File.Target)"
        }
    }
}

if (Test-Path $PluginPath) {
    $ExistingPlugin = Get-Content $PluginPath -Raw

    if ($ExistingPlugin.Trim() -ne $PluginContent.Trim()) {
        throw "Existing NXD plugin differs: $PluginPath"
    }
}

# All validation passed
foreach ($Directory in @("lsp", "syntax", "plugin")) {
    New-Item -ItemType Directory `
        -Force `
        -Path (Join-Path $Dest $Directory) | Out-Null
}

# Install missing configuration files
foreach ($File in $Files) {
    if (-not (Test-Path $File.Target)) {
        Copy-Item $File.Source $File.Target
        Write-Host "Installed: $($File.Target)"
    }
    else {
        Write-Host "Already installed: $($File.Target)"
    }
}

# Install activation plugin
if (-not (Test-Path $PluginPath)) {
    [System.IO.File]::WriteAllText(
        $PluginPath,
        $PluginContent + [Environment]::NewLine,
        [System.Text.UTF8Encoding]::new($false)
    )

    Write-Host "Installed: $PluginPath"
}
else {
    Write-Host "Already installed: $PluginPath"
}

Write-Host ""
Write-Host "NXD Neovim integration ready."
Write-Host "Configuration directory: $Dest"
Write-Host "Existing init.lua preserved."