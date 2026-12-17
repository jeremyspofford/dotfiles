# Shared PowerShell 7+ profile (also sourced by Windows PowerShell 5.1).
# Machine-only settings go in Microsoft.PowerShell_profile.local.ps1 beside this file.

$isWin = ($env:OS -eq 'Windows_NT') -or [bool](Get-Variable -Name IsWindows -ValueOnly -ErrorAction SilentlyContinue)
$isMac = [bool](Get-Variable -Name IsMacOS -ValueOnly -ErrorAction SilentlyContinue)
$isLin = [bool](Get-Variable -Name IsLinux -ValueOnly -ErrorAction SilentlyContinue)

if ($isWin) {
    $env:DOTFILES_PLATFORM = 'windows'
} elseif ($isMac) {
    $env:DOTFILES_PLATFORM = 'darwin'
} elseif ($isLin) {
    $env:DOTFILES_PLATFORM = 'linux'
} else {
    $env:DOTFILES_PLATFORM = 'unknown'
}
Remove-Variable -Name isWin, isMac, isLin -ErrorAction SilentlyContinue

# Activate mise only if installed; dotfiles never installs or pins tools.
if (Get-Command mise -ErrorAction SilentlyContinue) {
    (& mise activate pwsh) | Out-String | Invoke-Expression
}

# Activate starship prompt only if installed.
if (Get-Command starship -ErrorAction SilentlyContinue) {
    (& starship init powershell) | Out-String | Invoke-Expression
}

# Load optional machine-local overrides.
$localProfile = Join-Path $PSScriptRoot 'Microsoft.PowerShell_profile.local.ps1'
if (Test-Path -LiteralPath $localProfile) {
    . $localProfile
}
