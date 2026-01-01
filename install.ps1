# Claude Code TTS Hook Installer for Windows

$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$HookScript = Join-Path $ScriptDir "hooks\claude-tts-hook.ps1"
$ClaudeDir = Join-Path $env:USERPROFILE ".claude"
$SettingsFile = Join-Path $ClaudeDir "settings.json"
$InstallDir = Join-Path $env:USERPROFILE ".local\bin"
$InstallPath = Join-Path $InstallDir "claude-tts-hook.ps1"

Write-Host "Installing Claude Code TTS Hook..." -ForegroundColor Cyan

# Create directories
New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
New-Item -ItemType Directory -Force -Path $ClaudeDir | Out-Null

# Copy hook script
Copy-Item $HookScript $InstallPath -Force
Write-Host "Installed hook script to: $InstallPath"

# The command to run the PowerShell hook
$HookCommand = "powershell.exe -ExecutionPolicy Bypass -File `"$InstallPath`""

# Configure Claude Code settings
$NewHook = @{
    matcher = ""
    hooks = @(
        @{
            type = "command"
            command = $HookCommand
        }
    )
}

if (Test-Path $SettingsFile) {
    $settings = Get-Content $SettingsFile -Raw | ConvertFrom-Json

    # Ensure hooks structure exists
    if (-not $settings.hooks) {
        $settings | Add-Member -NotePropertyName "hooks" -NotePropertyValue @{}
    }
    if (-not $settings.hooks.PermissionRequest) {
        $settings.hooks | Add-Member -NotePropertyName "PermissionRequest" -NotePropertyValue @()
    }

    # Check if hook already exists
    $hookExists = $settings.hooks.PermissionRequest | Where-Object {
        $_.hooks[0].command -like "*claude-tts-hook.ps1*"
    }

    if (-not $hookExists) {
        $settings.hooks.PermissionRequest += $NewHook
    }

    $settings | ConvertTo-Json -Depth 10 | Set-Content $SettingsFile
    Write-Host "Updated existing settings: $SettingsFile"
}
else {
    $settings = @{
        hooks = @{
            PermissionRequest = @($NewHook)
        }
    }
    $settings | ConvertTo-Json -Depth 10 | Set-Content $SettingsFile
    Write-Host "Created new settings: $SettingsFile"
}

Write-Host ""
Write-Host "Installation complete!" -ForegroundColor Green
Write-Host ""
Write-Host "The hook will now speak permission requests when using Claude Code."
Write-Host "Restart Claude Code for changes to take effect."
