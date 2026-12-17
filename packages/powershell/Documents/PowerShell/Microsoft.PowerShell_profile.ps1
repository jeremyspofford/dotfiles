# Shared PowerShell 7+ profile.
# Machine-only settings go in Microsoft.PowerShell_profile.local.ps1 beside this file.

if ($IsWindows -or $env:OS -eq 'Windows_NT') {
    $env:DOTFILES_PLATFORM = 'windows'
} elseif ($IsMacOS) {
    $env:DOTFILES_PLATFORM = 'darwin'
} elseif ($IsLinux) {
    $env:DOTFILES_PLATFORM = 'linux'
} else {
    $env:DOTFILES_PLATFORM = 'unknown'
}

# Activate mise only if installed; dotfiles never installs or pins tools.
if (Get-Command mise -ErrorAction SilentlyContinue) {
    (& mise activate pwsh) | Out-String | Invoke-Expression
}

# Activate starship prompt only if installed.
if (Get-Command starship -ErrorAction SilentlyContinue) {
    Invoke-Expression (& starship init powershell)
}

# Load optional machine-local overrides.
$localProfile = Join-Path $PSScriptRoot 'Microsoft.PowerShell_profile.local.ps1'
if (Test-Path -LiteralPath $localProfile) {
    . $localProfile
}
