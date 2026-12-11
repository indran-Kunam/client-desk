# Creates "Client Desk" shortcuts on the Desktop and in the Start menu.
# Run by double-clicking Install.bat (or: right-click this file > Run with PowerShell).
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$page = Join-Path $root 'app\index.html'
$icon = Join-Path $root 'app\icon.ico'
$url  = ([Uri]$page).AbsoluteUri

$edge = $null
foreach ($k in 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\msedge.exe',
              'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\msedge.exe') {
  try { $edge = (Get-ItemProperty $k -ErrorAction Stop).'(default)'; if ($edge) { break } } catch {}
}
if (-not $edge) {
  foreach ($p in "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe",
                 "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe") { if (Test-Path $p) { $edge = $p; break } }
}
if (-not $edge) { Write-Host 'Microsoft Edge was not found. Install Edge, then run this again.'; Read-Host 'Press Enter to close'; exit 1 }

$shell = New-Object -ComObject WScript.Shell
$places = @([Environment]::GetFolderPath('Desktop'), (Join-Path ([Environment]::GetFolderPath('Programs')) ''))
foreach ($dir in $places) {
  $lnk = $shell.CreateShortcut((Join-Path $dir 'Client Desk.lnk'))
  $lnk.TargetPath = $edge
  $lnk.Arguments = "--app=`"$url`""
  $lnk.IconLocation = $icon
  $lnk.WorkingDirectory = $root
  $lnk.Description = 'Client Desk - mortgage client CRM'
  $lnk.Save()
}
Write-Host 'Done. "Client Desk" is now on your Desktop and in the Start menu.'
Read-Host 'Press Enter to close'
