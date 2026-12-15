# NetSim Lab UPDATE PACKAGE for Windows (per user, no administrator rights).
# Upgrades the installed copy in place: checks versions, backs up the current program files to
# %LOCALAPPDATA%\NetSim Lab\backups, replaces them, keeps your networks/settings (%APPDATA%\NetSim Lab), runs a self-check
# and prints old -> new version. Undo with: Update-NetSim.ps1 -Rollback
param([switch]$Force, [switch]$Rollback, [switch]$Run)
$ErrorActionPreference = 'Stop'
$Src = Split-Path -Parent $MyInvocation.MyCommand.Path
. (Join-Path $Src 'lib\NetSimCommon.ps1')
$running = Get-CimInstance Win32_Process -Filter "Name like 'python%'" -ErrorAction SilentlyContinue | Where-Object { $_.CommandLine -match 'netsim_desktop' }
if ($running -and -not $Force) { Die 'NetSim Lab is open. Close it first (File > Quit) so your latest changes are saved, then run this again.' }
if ($Rollback) {
  $last = Get-ChildItem -Path $Backups -Filter 'program-*.zip' -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1
  if (-not $last) { Die "No backups found in $Backups" }
  $old = Get-InstalledVersion
  Say "Rolling back to $($last.Name)"
  if (Test-Path $Prog) { Remove-Item -Recurse -Force $Prog }
  Expand-Archive -Path $last.FullName -DestinationPath $Base -Force
  Link-Program
  Say "Rolled back: $AppName $old -> $(Get-InstalledVersion). Your data was not touched."
  exit 0
}
Test-Src
$Old = Get-InstalledVersion
$New = Get-PackageVersion
if (-not $Old) { Warn 'No installed copy found - running a fresh install.'; & (Join-Path $Src 'Install-NetSim.ps1') -Run:$Run; exit $LASTEXITCODE }
Write-Host "    Installed version: $Old"
Write-Host "    Package version:   $New"
if ($Old -eq $New -and -not $Force) { Say "Already up to date ($New). Use -Force to reinstall the same version."; exit 0 }
if (([version]$New) -lt ([version]$Old) -and -not $Force) { Die "This package ($New) is older than what's installed ($Old). Use -Force to downgrade." }
$py = Find-Python
New-Item -ItemType Directory -Force -Path $Backups, $Data | Out-Null
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$bk = Join-Path $Backups "program-$Old-$stamp.zip"
Say "Backing up the current program files -> $bk"
Compress-Archive -Path $Prog -DestinationPath $bk -Force
$state = Join-Path $Data 'state.json'; if (Test-Path $state) { Copy-Item $state (Join-Path $Backups "state-$Old-$stamp.json") }
Get-ChildItem $Backups -Filter 'program-*.zip' | Sort-Object LastWriteTime -Descending | Select-Object -Skip 5 | Remove-Item -Force
Get-ChildItem $Backups -Filter 'state-*.json' | Sort-Object LastWriteTime -Descending | Select-Object -Skip 5 | Remove-Item -Force
$oldReq = ''; $rq = Join-Path $Prog 'requirements.txt'; if (Test-Path $rq) { $oldReq = (Get-FileHash $rq).Hash }
Say "Installing $New"
$tmp = "$Prog.new"; if (Test-Path $tmp) { Remove-Item -Recurse -Force $tmp }
Copy-Program $tmp
$prev = "$Prog.old"; if (Test-Path $prev) { Remove-Item -Recurse -Force $prev }
Rename-Item $Prog $prev; Rename-Item $tmp $Prog
$newReq = (Get-FileHash (Join-Path $Prog 'requirements.txt')).Hash
Ensure-Venv $py ($oldReq -ne $newReq)
Link-Program
Write-Shortcuts
$got = Self-Check
if ($got -ne "$AppName $New") {
  Warn "Self-check failed (got '$got'). Restoring $Old..."
  Remove-Item -Recurse -Force $Prog; Rename-Item $prev $Prog; Link-Program
  Die "Update undone; $AppName $Old is still installed. Backup kept at $bk"
}
Remove-Item -Recurse -Force $prev
Write-Host ''
Say "Updated $($AppName): $Old -> $New"
Write-Host "    Kept:   your networks and settings in $Data"
Write-Host "    Backup: $bk   (undo with Update-NetSim.ps1 -Rollback)"
Write-Host "    Window: $(Window-Mode)"
if ($Run) { Start-Process -FilePath $VenvPyW -ArgumentList '-m', 'netsim_desktop' -WorkingDirectory $Prog }
