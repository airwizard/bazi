param(
    [ValidateSet('menu', 'ziwei', 'bazi')]
    [string]$Mode = 'menu',

    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$Arguments
)

$ErrorActionPreference = 'Stop'
$localNodeDir = Join-Path $PSScriptRoot '.tools\node-v24.24.0-win-x64'
if (Test-Path (Join-Path $localNodeDir 'node.exe')) {
    $env:PATH = "$localNodeDir;$env:PATH"
}
$ziweiDir = Join-Path $PSScriptRoot 'engines\ziwei-doushu'
$baziScript = Join-Path $PSScriptRoot 'launch_bazi.py'

function Start-Ziwei {
    if (-not (Test-Path (Join-Path $ziweiDir 'package.json'))) {
        throw 'Ziwei engine is not installed. Run setup.ps1 from this directory first.'
    }
    if (-not (Get-Command npm.cmd -ErrorAction SilentlyContinue)) {
        throw 'npm.cmd was not found on PATH. Install Node.js and rerun setup.ps1.'
    }

    foreach ($name in @('COPILOT_GITHUB_TOKEN', 'GITHUB_TOKEN', 'GITHUB_COPILOT_API_TOKEN', 'COPILOT_API_URL')) {
        [Environment]::SetEnvironmentVariable($name, $null, 'Process')
    }
    if ($env:GH_TOKEN) {
        Write-Host 'Using the inherited GH_TOKEN only for this loopback Copilot server; it is not saved.'
    }

    Push-Location $ziweiDir
    try {
        & npm.cmd run dev -- --hostname 127.0.0.1
        if ($LASTEXITCODE -ne 0) {
            throw "Ziwei server exited with code $LASTEXITCODE."
        }
    } finally {
        Pop-Location
    }
}

function Start-Bazi {
    if (-not (Get-Command python -ErrorAction SilentlyContinue)) {
        throw 'Python was not found on PATH.'
    }
    & python $baziScript @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "Bazi chart command exited with code $LASTEXITCODE."
    }
}

if ($Mode -eq 'menu') {
    Write-Host 'Local chart engines'
    Write-Host '  1) Ziwei Doushu (Next.js)'
    Write-Host '  2) Bazi / Four Pillars (Python)'
    $selection = Read-Host 'Select 1 or 2'
    switch ($selection) {
        '1' { Start-Ziwei }
        '2' { Start-Bazi }
        default { throw "Invalid selection '$selection'. Choose 1 or 2." }
    }
} elseif ($Mode -eq 'ziwei') {
    Start-Ziwei
} else {
    Start-Bazi
}
