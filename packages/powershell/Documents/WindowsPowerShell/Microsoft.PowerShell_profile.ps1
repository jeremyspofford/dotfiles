# Thin loader for Windows PowerShell 5.1.
# Delegates to the shared PowerShell profile if present.
$sharedProfile = Join-Path $HOME 'Documents\PowerShell\Microsoft.PowerShell_profile.ps1'
if (Test-Path -LiteralPath $sharedProfile) {
    . $sharedProfile
}
