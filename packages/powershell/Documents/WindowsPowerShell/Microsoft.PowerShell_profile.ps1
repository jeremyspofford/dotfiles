# Thin loader for Windows PowerShell 5.1.
# Resolves the shared PowerShell profile relative to this file so it works with
# standard or redirected Documents folders.
$sharedProfile = Join-Path (Split-Path $PSScriptRoot -Parent) 'PowerShell\Microsoft.PowerShell_profile.ps1'
if (Test-Path -LiteralPath $sharedProfile) {
    . $sharedProfile
}
