# One command to install what is needed and run a project.
#   .\run.ps1                 -> love-words-flower (default)
#   .\run.ps1 rose|heart|sakura|sakura-reel|krishna
#   .\run.ps1 -SetupOnly      -> install everything, run nothing
#   .\run.ps1 krishna -Python -> also installs the Python packages (krishna / heart MP4 export)
param(
  [ValidateSet('flower','rose','heart','sakura','sakura-reel','krishna')]
  [string]$Project = 'flower',
  [switch]$SetupOnly,
  [switch]$Python
)
$ErrorActionPreference = 'Stop'
$Root = $PSScriptRoot

function Write-Step($m) { Write-Host "`n==> $m" -ForegroundColor Magenta }

function Update-PathFromRegistry {
  $env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User')
}

function Assert-Node {
  if (Get-Command node -ErrorAction SilentlyContinue) {
    $v = [int]((node -v).TrimStart('v').Split('.')[0])
    if ($v -ge 18) { Write-Host "Node $(node -v) found."; return }
    Write-Host "Node $(node -v) is too old (need 18+)."
  }
  Write-Step 'Installing Node.js LTS with winget'
  if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    throw 'winget is not available. Install Node.js 18+ from https://nodejs.org and run this again.'
  }
  winget install -e --id OpenJS.NodeJS.LTS --accept-source-agreements --accept-package-agreements
  Update-PathFromRegistry
  if (-not (Get-Command node -ErrorAction SilentlyContinue)) {
    throw 'Node.js was installed but is not on PATH yet. Close this window, open a new one, and run again.'
  }
}

function Install-NpmProject($dir) {
  $p = Join-Path $Root $dir
  if (Test-Path (Join-Path $p 'node_modules')) { Write-Host "$dir : packages already installed."; return }
  Write-Step "npm install in $dir"
  Push-Location $p
  try { npm install; if ($LASTEXITCODE) { throw "npm install failed in $dir" } } finally { Pop-Location }
}

function Assert-Python {
  $py = Get-Command python -ErrorAction SilentlyContinue
  if (-not $py -or $py.Source -like '*WindowsApps*') {
    Write-Step 'Installing Python 3.12 with winget'
    winget install -e --id Python.Python.3.12 --accept-source-agreements --accept-package-agreements
    Update-PathFromRegistry
  }
  Write-Step 'Installing Python packages'
  python -m pip install --upgrade numpy opencv-python pillow imageio-ffmpeg scipy playwright
  if ($LASTEXITCODE) { throw 'pip install failed' }
  python -m playwright install chromium
}

function Open-WhenReady($url) {
  # opens the browser once the local server answers
  Start-Job -ArgumentList $url -ScriptBlock {
    param($u)
    for ($i = 0; $i -lt 90; $i++) {
      try { Invoke-WebRequest $u -UseBasicParsing -TimeoutSec 2 | Out-Null; Start-Process $u; return } catch { Start-Sleep 1 }
    }
  } | Out-Null
}

# ---------- setup ----------
Write-Step 'Checking Node.js'
Assert-Node
Install-NpmProject 'love-words-flower'
Install-NpmProject 'particle-rose-bouquet'
if ($Python -or $Project -eq 'krishna') { Assert-Python }

if ($SetupOnly) { Write-Step 'Setup finished. Nothing started (-SetupOnly).'; return }

# ---------- run ----------
switch ($Project) {
  'flower' {
    Write-Step 'Starting love-words-flower (Ctrl+C to stop)'
    Set-Location (Join-Path $Root 'love-words-flower'); npx vite --open
  }
  'rose' {
    Write-Step 'Starting particle-rose-bouquet (Ctrl+C to stop)'
    Set-Location (Join-Path $Root 'particle-rose-bouquet'); npx vite --open
  }
  'heart' {
    Write-Step 'Serving love-heart-td on http://localhost:5180 (Ctrl+C to stop)'
    Open-WhenReady 'http://localhost:5180'
    Set-Location (Join-Path $Root 'love-heart-td'); npx --yes serve -l 5180 .
  }
  'sakura' {
    Write-Step 'Opening code-sakura.html'
    Start-Process (Join-Path $Root 'code-sakura\code-sakura.html')
  }
  'sakura-reel' {
    Write-Step 'Serving code-sakura reel on http://localhost:5181 (Ctrl+C to stop)'
    Open-WhenReady 'http://localhost:5181'
    Set-Location (Join-Path $Root 'code-sakura\reel'); npx --yes serve -l 5181 .
  }
  'krishna' {
    Write-Step 'Rendering krishna-beats to krishna-beats\krishna_video.mp4 (takes a while)'
    Set-Location (Join-Path $Root 'krishna-beats'); python krishna_beats.py --render krishna_video.mp4
    if ($LASTEXITCODE -eq 0) { Start-Process (Join-Path $Root 'krishna-beats\krishna_video.mp4') }
  }
}
