# NetSim Lab installer for Windows 10/11 (per user, no administrator rights).
#   powershell -ExecutionPolicy Bypass -File Install-NetSim.ps1            install (runs the updater if already installed)
#   powershell -ExecutionPolicy Bypass -File Install-NetSim.ps1 -Uninstall [-Purge]
param([switch]$Uninstall, [switch]$Purge, [switch]$Run)
$ErrorActionPreference = 'Stop'
$Src = Split-Path -Parent $MyInvocation.MyCommand.Path
. (Join-Path $Src 'lib\NetSimCommon.ps1')
if ($Uninstall) {
  Say "Removing $AppName"
  foreach ($p in @($Prog, $Venv)) { if (Test-Path $p) { Remove-Item -Recurse -Force $p } }
  foreach ($dir in @([Environment]::GetFolderPath('Programs'), [Environment]::GetFolderPath('Desktop'))) { $l = Join-Path $dir 'NetSim Lab.lnk'; if (Test-Path $l) { Remove-Item -Force $l } }
  if ($Purge) { foreach ($p in @($Base, $Data)) { if (Test-Path $p) { Remove-Item -Recurse -Force $p } }; Say 'Your saved networks and settings were deleted too.' } else { Write-Host "Your networks and settings are kept in $Data" }
  exit 0
}
Test-Src
if (Get-InstalledVersion) {
  Say "$AppName $(Get-InstalledVersion) is already installed - running the updater instead"
  & (Join-Path $Src 'Update-NetSim.ps1') -Run:$Run
  exit $LASTEXITCODE
}
$New = Get-PackageVersion
Say "Installing $AppName $New"
$py = Find-Python
New-Item -ItemType Directory -Force -Path $Base, $Backups, $Data | Out-Null
Copy-Program $Prog
Ensure-Venv $py $false
Link-Program
Write-Shortcuts
$got = Self-Check
if ($got -ne "$AppName $New") { Die "Self-check failed (got '$got'). Re-run the installer." }
Write-Host ''
Say "Installed: $got"
Write-Host "    Window:  $(Window-Mode)"
Write-Host "    Program: $Prog"
Write-Host "    Your data (networks, settings): $Data"
Write-Host '    Start it: Start menu or desktop shortcut "NetSim Lab"'
Write-Host '    Update later: unzip the newer NetSim-Desktop.zip and double-click Update-NetSim.bat'
if ($Run) { Start-Process -FilePath $VenvPyW -ArgumentList '-m', 'netsim_desktop' -WorkingDirectory $Prog }
