# Shared by Install-NetSim.ps1 and Update-NetSim.ps1. Per-user, no administrator rights needed.
$AppName  = 'NetSim Lab'
$Base     = Join-Path $env:LOCALAPPDATA 'NetSim Lab'
$Prog     = Join-Path $Base 'program'
$Venv     = Join-Path $Base 'venv'
$Backups  = Join-Path $Base 'backups'
$Data     = Join-Path $env:APPDATA 'NetSim Lab'
$VenvPy   = Join-Path $Venv 'Scripts\python.exe'
$VenvPyW  = Join-Path $Venv 'Scripts\pythonw.exe'
function Say($m)  { Write-Host "==> $m" -ForegroundColor Green }
function Warn($m) { Write-Host "[!] $m" -ForegroundColor Yellow }
function Die($m)  { Write-Host "[x] $m" -ForegroundColor Red; exit 1 }
function Test-Src { if (-not ((Test-Path (Join-Path $Src 'netsim_desktop')) -and (Test-Path (Join-Path $Src 'web\index.html')) -and (Test-Path (Join-Path $Src 'VERSION')))) { Die 'Run this from the unzipped NetSim-Desktop folder.' } }
function Get-InstalledVersion { $v = Join-Path $Prog 'VERSION'; if (Test-Path $v) { (Get-Content $v -Raw).Trim() } else { '' } }
function Get-PackageVersion { (Get-Content (Join-Path $Src 'VERSION') -Raw).Trim() }
function Find-Python {
  foreach ($c in @(@('py', '-3'), @('python'), @('python3'))) {
    $exe = Get-Command $c[0] -ErrorAction SilentlyContinue
    if ($exe) {
      $args2 = @(); if ($c.Count -gt 1) { $args2 += $c[1] }
      $ok = & $exe.Source @args2 -c 'import sys; print(1 if sys.version_info >= (3, 9) else 0)' 2>$null
      if ($ok -eq '1') { return ,(@($exe.Source) + $args2) }
    }
  }
  Die 'Python 3.9 or newer is needed. Install it from https://www.python.org/downloads/ (tick "Add python.exe to PATH") or run:  winget install Python.Python.3.12   then run this again.'
}
function Copy-Program($dest) {
  New-Item -ItemType Directory -Force -Path $dest | Out-Null
  foreach ($i in @('netsim_desktop', 'web', 'icons', 'VERSION', 'requirements.txt')) { Copy-Item -Recurse -Force (Join-Path $Src $i) $dest }
  Get-ChildItem -Path $dest -Recurse -Directory -Filter '__pycache__' -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
}
function Ensure-Venv($py, [bool]$forcePip) {
  if (-not (Test-Path $VenvPy)) {
    Say "Creating a private Python environment in $Venv"
    $exe = $py[0]; $rest = @(); if ($py.Count -gt 1) { $rest = $py[1..($py.Count - 1)] }
    & $exe @rest -m venv $Venv
    if (-not (Test-Path $VenvPy)) { Die 'Could not create the Python environment.' }
  }
  & $VenvPy -c 'import PySide6.QtWebEngineWidgets' 2>$null
  if ($LASTEXITCODE -eq 0 -and -not $forcePip) { return }
  Say 'Installing the desktop window engine (PySide6 + Qt WebEngine, about 300 MB, one time only)'
  & $VenvPy -m pip install --upgrade --quiet pip 2>$null | Out-Null
  & $VenvPy -m pip install --quiet -r (Join-Path $Prog 'requirements.txt')
  if ($LASTEXITCODE -ne 0) { Warn 'Could not install PySide6 (offline?). NetSim Lab will open in an Edge app window instead. Run the updater again later to get the built-in window.' }
}
function Link-Program {
  $sp = & $VenvPy -c 'import sysconfig; print(sysconfig.get_paths()["purelib"])'
  Set-Content -Path (Join-Path $sp 'netsim-lab.pth') -Value $Prog -Encoding ASCII
}
function Write-Shortcuts {
  $ws = New-Object -ComObject WScript.Shell
  $target = $VenvPyW; if (-not (Test-Path $target)) { $target = $VenvPy }
  $ico = Join-Path $Prog 'icons\netsim-lab.ico'
  foreach ($dir in @([Environment]::GetFolderPath('Programs'), [Environment]::GetFolderPath('Desktop'))) {
    $lnk = $ws.CreateShortcut((Join-Path $dir 'NetSim Lab.lnk'))
    $lnk.TargetPath = $target; $lnk.Arguments = '-m netsim_desktop'; $lnk.WorkingDirectory = $Prog
    if (Test-Path $ico) { $lnk.IconLocation = $ico }
    $lnk.Description = 'NetSim Lab network simulator'; $lnk.Save()
  }
}
function Self-Check { $o = & $VenvPy -m netsim_desktop --version 2>$null; if ($o) { ($o | Select-Object -First 1).Trim() } else { '' } }
function Window-Mode { & $VenvPy -c 'import PySide6.QtWebEngineWidgets' 2>$null; if ($LASTEXITCODE -eq 0) { 'built-in desktop window (Qt WebEngine)' } else { 'Edge/Chrome app window (built-in window engine not installed)' } }
