# Apply the Windows dotfiles packages to throwaway homes using robocopy and
# chezmoi import, and verify PowerShell profile parsing and sourcing.
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$repo = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$tempBase = if ($env:RUNNER_TEMP) { $env:RUNNER_TEMP } else { [System.IO.Path]::GetTempPath() }
$work = Join-Path $tempBase ("dotfiles-test-" + [System.Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Force $work | Out-Null

function Fail([string]$Message) {
    Write-Error "FAIL: $Message"
    exit 1
}

function Ok([string]$Message) {
    Write-Host "ok: $Message"
}

function Seed-Existing([string]$HomeDir) {
    New-Item -ItemType Directory -Force (Join-Path $HomeDir '.ssh') | Out-Null
    New-Item -ItemType Directory -Force (Join-Path $HomeDir '.config') | Out-Null
    Set-Content -Path (Join-Path $HomeDir '.gitconfig') -Value "[user]`n`tname = Keep Me`n" -NoNewline
    Set-Content -Path (Join-Path $HomeDir '.ssh\config') -Value "Host keep`n" -NoNewline
    Set-Content -Path (Join-Path $HomeDir '.config\unmanaged.txt') -Value "keep-unmanaged`n" -NoNewline
}

function Verify-Home([string]$HomeDir, [string]$Label) {
    $expected = @(
        'Documents\PowerShell\Microsoft.PowerShell_profile.ps1',
        'Documents\WindowsPowerShell\Microsoft.PowerShell_profile.ps1',
        '.config\git\config',
        '.config\git\ignore',
        '.config\starship.toml'
    )
    foreach ($rel in $expected) {
        if (-not (Test-Path -LiteralPath (Join-Path $HomeDir $rel))) {
            Fail "$Label`: missing expected file $rel"
        }
    }
    if ((Test-Path -LiteralPath (Join-Path $HomeDir '.zshrc')) -or (Test-Path -LiteralPath (Join-Path $HomeDir '.bashrc'))) {
        Fail "$Label`: POSIX shell files applied to Windows home"
    }

    $oldHome = $env:HOME
    $oldProfile = $env:USERPROFILE
    try {
        $env:HOME = $HomeDir
        $env:USERPROFILE = $HomeDir
        Push-Location $HomeDir
        try {
            $pullFf = (& git config pull.ff).Trim()
            if ($pullFf -ne 'only') {
                Fail "$Label`: shared Git defaults not in effect (pull.ff=$pullFf)"
            }
            $userName = (& git config --global user.name).Trim()
            if ($userName -ne 'Keep Me') {
                Fail "$Label`: existing .gitconfig was overwritten (user.name=$userName)"
            }
        } finally {
            Pop-Location
        }
    } finally {
        $env:HOME = $oldHome
        $env:USERPROFILE = $oldProfile
    }

    $sshCfg = Get-Content -Raw (Join-Path $HomeDir '.ssh\config')
    if ($sshCfg -ne "Host keep`n") {
        Fail "$Label`: existing .ssh/config was changed"
    }
    $unmanaged = Get-Content -Raw (Join-Path $HomeDir '.config\unmanaged.txt')
    if ($unmanaged -ne "keep-unmanaged`n") {
        Fail "$Label`: unmanaged file in .config was changed"
    }
    Ok "$Label`: files, git defaults, and preserved local files"
}

try {
    # Guard against manager lock-in files inside packages/.
    $badFiles = Get-ChildItem -Path (Join-Path $repo 'packages') -Recurse -Force |
        Where-Object { $_.Name -like '.chezmoi*' -or $_.Name -like '*.tmpl' -or $_.Name -like 'dot_*' }
    if ($badFiles) {
        Fail ("manager-specific files found in packages/: " + (($badFiles | ForEach-Object FullName) -join ', '))
    }
    Ok "no manager-specific files in packages/"

    # Validate syntax of all PowerShell profiles.
    $psFiles = Get-ChildItem -Path (Join-Path $repo 'packages\powershell') -Recurse -Filter '*.ps1'
    foreach ($f in $psFiles) {
        $tokens = $null
        $errors = $null
        [void][System.Management.Automation.Language.Parser]::ParseFile($f.FullName, [ref]$tokens, [ref]$errors)
        if ($errors -and $errors.Count -gt 0) {
            Fail ("PowerShell parse error in $($f.FullName): " + ($errors[0].Message))
        }
    }
    Ok "PowerShell profiles parse with zero errors"

    $pkgs = @('powershell', 'git', 'starship')

    # --- Mode 1: Plain copy (robocopy) ---
    $homeCopy = Join-Path $work 'home-robocopy'
    Seed-Existing $homeCopy
    foreach ($pkg in $pkgs) {
        $src = Join-Path $repo "packages\$pkg"
        & robocopy $src $homeCopy /E /NFL /NDL /NJH /NJS /NC /NS /NP | Out-Null
        if ($LASTEXITCODE -ge 8) {
            Fail "robocopy failed for $pkg with exit code $LASTEXITCODE"
        }
    }
    Verify-Home $homeCopy 'robocopy'

    # Source the profile in a clean child pwsh process with a local override file.
    $profilePath = Join-Path $homeCopy 'Documents\PowerShell\Microsoft.PowerShell_profile.ps1'
    $localPath = Join-Path $homeCopy 'Documents\PowerShell\Microsoft.PowerShell_profile.local.ps1'
    Set-Content -Path $localPath -Value "`$env:LOCAL_PROFILE_LOADED = 'yes'"
    $cmd = '. "' + $profilePath + '"; Write-Output ($env:DOTFILES_PLATFORM + "|" + $env:LOCAL_PROFILE_LOADED)'
    $probe = & pwsh -NoProfile -Command $cmd
    if ($LASTEXITCODE -ne 0 -or ($probe -join '') -ne 'windows|yes') {
        Fail "PowerShell profile source failed: output='$probe', exit=$LASTEXITCODE"
    }
    Ok "PowerShell profile sources cleanly and loads local override"

    # --- Mode 2: chezmoi import ---
    if (Get-Command chezmoi -ErrorAction SilentlyContinue) {
        $homeChezmoi = Join-Path $work 'home-chezmoi'
        Seed-Existing $homeChezmoi
        $oldHome = $env:HOME
        $oldProfile = $env:USERPROFILE
        $oldXdgConfig = $env:XDG_CONFIG_HOME
        $oldXdgData = $env:XDG_DATA_HOME
        $oldXdgCache = $env:XDG_CACHE_HOME
        try {
            $env:HOME = $homeChezmoi
            $env:USERPROFILE = $homeChezmoi
            $env:XDG_CONFIG_HOME = Join-Path $homeChezmoi '.config'
            $env:XDG_DATA_HOME = Join-Path $homeChezmoi '.local\share'
            $env:XDG_CACHE_HOME = Join-Path $homeChezmoi '.cache'

            & chezmoi init
            if ($LASTEXITCODE -ne 0) { Fail "chezmoi init failed ($LASTEXITCODE)" }

            foreach ($pkg in $pkgs) {
                $archive = Join-Path $work "$pkg.tar"
                & tar -C (Join-Path $repo "packages\$pkg") -cf $archive .
                if ($LASTEXITCODE -ne 0) { Fail "tar failed for $pkg ($LASTEXITCODE)" }
                & chezmoi import --destination $homeChezmoi $archive
                if ($LASTEXITCODE -ne 0) { Fail "chezmoi import failed for $pkg ($LASTEXITCODE)" }
            }

            & chezmoi apply --force
            if ($LASTEXITCODE -ne 0) { Fail "chezmoi apply failed ($LASTEXITCODE)" }

            & chezmoi verify
            if ($LASTEXITCODE -ne 0) { Fail "chezmoi verify failed ($LASTEXITCODE)" }
        } finally {
            $env:HOME = $oldHome
            $env:USERPROFILE = $oldProfile
            $env:XDG_CONFIG_HOME = $oldXdgConfig
            $env:XDG_DATA_HOME = $oldXdgData
            $env:XDG_CACHE_HOME = $oldXdgCache
        }
        Verify-Home $homeChezmoi 'chezmoi'
        Ok "chezmoi import, apply, and verify clean on Windows"
    } else {
        Fail "chezmoi not found on PATH"
    }
} finally {
    Remove-Item -Recurse -Force $work -ErrorAction SilentlyContinue
}
