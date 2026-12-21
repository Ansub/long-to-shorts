# Native Windows setup, compatible with Windows PowerShell 5.1 and PowerShell 7.
# Run: powershell -NoProfile -File .\setup.ps1
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$Cache = if ($env:LONG_TO_SHORTS_CACHE) { $env:LONG_TO_SHORTS_CACHE } else { Join-Path $HOME '.cache\long-to-shorts' }
$env:LONG_TO_SHORTS_CACHE = $Cache
$env:PYTHONUTF8 = '1'
$Bin = Join-Path $Cache 'bin'
$Venv = Join-Path $Cache 'venv'
$Py = Join-Path $Venv 'Scripts\python.exe'
New-Item -ItemType Directory -Force -Path $Bin | Out-Null

function Refresh-Path {
    $env:PATH = "$Bin;" + [Environment]::GetEnvironmentVariable('Path', 'User') + ';' + [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + $env:PATH
}
function Invoke-Checked {
    param([string]$Exe, [string[]]$Arguments)
    & $Exe @Arguments
    if ($LASTEXITCODE -ne 0) { throw "$Exe failed with exit code $LASTEXITCODE. Rerun setup after fixing the reported error." }
}
Refresh-Path
$Missing = @('ffmpeg.exe', 'ffprobe.exe', 'whisper-cli.exe') | Where-Object {
    -not (Get-Command $_ -ErrorAction SilentlyContinue)
}
if ($Missing) {
    throw "Missing tools: $($Missing -join ', '). See Prerequisites in README.md, then rerun setup."
}

# Prefer a known per-user Python over the Windows Store execution alias.
$Python = Join-Path $env:LOCALAPPDATA 'Programs\Python\Python312\python.exe'
if (-not (Test-Path $Python)) {
    $Candidate = Get-Command python.exe -ErrorAction SilentlyContinue
    if ($Candidate -and $Candidate.Source -notlike '*\WindowsApps\*') {
        & $Candidate.Source -c 'import sys; sys.exit(0 if sys.version_info >= (3, 10) else 1)'
        if ($LASTEXITCODE -eq 0) { $Python = $Candidate.Source }
    }
}
if (-not (Test-Path $Python)) {
    # A custom/all-users Python may only be registered with the py launcher.
    $Launcher = Get-Command py.exe -ErrorAction SilentlyContinue
    if ($Launcher) {
        $Located = & $Launcher.Source -3 -c 'import sys; print(sys.executable) if sys.version_info >= (3, 10) else sys.exit(1)'
        if ($LASTEXITCODE -eq 0 -and $Located -and (Test-Path $Located)) { $Python = $Located }
    }
}
if (-not (Test-Path $Python)) { throw 'Install Python 3.10 or newer and rerun setup.' }

if (-not (Test-Path $Py)) { Invoke-Checked $Python @('-m', 'venv', $Venv) }
Invoke-Checked $Py @('-m', 'pip', 'install', '--quiet', '--only-binary=:all:', 'pillow', 'resvg-py>=0.3,<1')
Invoke-Checked $Py @((Join-Path $PSScriptRoot 'scripts\check_setup.py'))
Invoke-Checked $Py @('-c', 'import sys; sys.path.insert(0, sys.argv[1]); from platform_tools import download_model; download_model()', (Join-Path $PSScriptRoot 'scripts'))
New-Item -ItemType Directory -Force -Path (Join-Path $HOME '.config\long-to-shorts\fonts') | Out-Null
Write-Host 'long-to-shorts is ready. In Claude Code, type /long-to-shorts.'
