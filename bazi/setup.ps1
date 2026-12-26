$ErrorActionPreference = 'Stop'

$enginesDir = Join-Path $PSScriptRoot 'engines'
$ziweiDir = Join-Path $enginesDir 'ziwei-doushu'
$baziDir = Join-Path $enginesDir 'bazi-skill'

$ziweiUrl = 'https://github.com/Renhuai123/ziwei-doushu.git'
$ziweiCommit = '177186079d08fe5bacb80b58edefe7935071e24f'
$baziUrl = 'https://github.com/jinchenma94/bazi-skill.git'
$baziCommit = 'de259a6e715e47899ac6cb9f5867be6ed9e3a5c3'

$localNodeDir = Join-Path $PSScriptRoot '.tools\node-v24.24.0-win-x64'
if (Test-Path (Join-Path $localNodeDir 'node.exe')) {
    $env:PATH = "$localNodeDir;$env:PATH"
}

if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    throw 'Git was not found on PATH.'
}
if (-not (Get-Command npm.cmd -ErrorAction SilentlyContinue)) {
    throw 'npm.cmd was not found on PATH. Install Node.js 20.19+ or 22.12+, then rerun setup.'
}
$nodeVersion = (& node.exe --version).Trim()
if ($LASTEXITCODE -ne 0 -or $nodeVersion -notmatch '^v(\d+)\.(\d+)') {
    throw "Could not determine the Node.js version (reported '$nodeVersion')."
}
$nodeMajor = [int]$Matches[1]
$nodeMinor = [int]$Matches[2]
if (
    $nodeMajor -lt 20 -or
    ($nodeMajor -eq 20 -and $nodeMinor -lt 19) -or
    ($nodeMajor -eq 21) -or
    ($nodeMajor -eq 22 -and $nodeMinor -lt 12)
) {
    throw "Node.js 20.19 or newer, or 22.12 or newer, is required; found $nodeVersion."
}

function Invoke-Git {
    param(
        [Parameter(Mandatory = $true)][string]$WorkingDirectory,
        [Parameter(Mandatory = $true)][string[]]$GitArguments
    )

    & git -C $WorkingDirectory @GitArguments
    if ($LASTEXITCODE -ne 0) {
        throw "Git command failed in '$WorkingDirectory' (exit code $LASTEXITCODE)."
    }
}

function Initialize-PinnedCheckout {
    param(
        [Parameter(Mandatory = $true)][string]$Directory,
        [Parameter(Mandatory = $true)][string]$RemoteUrl,
        [Parameter(Mandatory = $true)][string]$Commit
    )

    if (-not (Test-Path (Join-Path $Directory '.git'))) {
        if (Test-Path $Directory) {
            $existing = Get-ChildItem -Force $Directory
            if ($existing.Count -gt 0) {
                throw "Refusing to use non-empty, non-Git engine directory '$Directory'."
            }
        } else {
            New-Item -ItemType Directory -Path $Directory -Force | Out-Null
        }

        Invoke-Git -WorkingDirectory $Directory -GitArguments @('init')
        Invoke-Git -WorkingDirectory $Directory -GitArguments @('remote', 'add', 'origin', $RemoteUrl)
    } else {
        $actualUrl = (& git -C $Directory remote get-url origin).Trim()
        if ($LASTEXITCODE -ne 0 -or $actualUrl -ne $RemoteUrl) {
            throw "Engine directory '$Directory' does not have the expected origin '$RemoteUrl'."
        }
    }

    $currentCommit = (& git -C $Directory rev-parse HEAD 2>$null).Trim()
    $hasCurrentCommit = $LASTEXITCODE -eq 0 -and $currentCommit
    if (-not $hasCurrentCommit -or $currentCommit -ne $Commit) {
        Invoke-Git -WorkingDirectory $Directory -GitArguments @('fetch', '--depth', '1', 'origin', $Commit)
        $worktreeStatus = (& git -C $Directory status --porcelain).Trim()
        if ($LASTEXITCODE -ne 0) {
            throw "Could not inspect engine worktree '$Directory'."
        }
        if ($worktreeStatus) {
            throw "Engine checkout '$Directory' has local changes; refusing to replace them."
        }
        Invoke-Git -WorkingDirectory $Directory -GitArguments @('checkout', '--detach', 'FETCH_HEAD')
    } else {
        Write-Output "Pinned commit $Commit is already present; skipping the network fetch."
    }
    $actualCommit = (& git -C $Directory rev-parse HEAD).Trim()
    if ($LASTEXITCODE -ne 0 -or $actualCommit -ne $Commit) {
        throw "Expected commit $Commit in '$Directory', got '$actualCommit'."
    }
    Write-Output "Verified pinned commit $actualCommit in $Directory"
}

New-Item -ItemType Directory -Path $enginesDir -Force | Out-Null
Initialize-PinnedCheckout -Directory $ziweiDir -RemoteUrl $ziweiUrl -Commit $ziweiCommit
Initialize-PinnedCheckout -Directory $baziDir -RemoteUrl $baziUrl -Commit $baziCommit

$integrationPatch = Join-Path $PSScriptRoot 'patches\ziwei-integration.patch'
if (-not (Test-Path $integrationPatch)) {
    throw "Required integration patch was not found: '$integrationPatch'."
}
$patchCheck = & git -C $ziweiDir apply --check $integrationPatch 2>&1
if ($LASTEXITCODE -eq 0) {
    Invoke-Git -WorkingDirectory $ziweiDir -GitArguments @('apply', $integrationPatch)
    Write-Output 'Applied the local Ziwei, Copilot, and Bazi web integration.'
} else {
    $reverseCheck = & git -C $ziweiDir apply --reverse --check $integrationPatch 2>&1
    if ($LASTEXITCODE -ne 0) {
        throw "Integration patch does not apply cleanly to the pinned Ziwei checkout. $patchCheck"
    }
    Write-Output 'Local web integration patch is already applied.'
}

Push-Location $ziweiDir
try {
    & npm.cmd ci
    if ($LASTEXITCODE -ne 0) {
        throw "npm ci failed in '$ziweiDir' (exit code $LASTEXITCODE)."
    }
} finally {
    Pop-Location
}

Write-Output 'Setup complete. No optional datasets were downloaded; the bundled official Copilot SDK requires existing GitHub/Copilot authorization for interpretation.'
