<#
  CIS IIS 10 v1.2.1 - 1.7. Ensure 'WebDav' feature is disabled
  Script doc lap, khong can file khac. Chay PowerShell bang quyen Administrator.

    .\1.7-WebDav.ps1          chi kiem tra, khong thay doi gi
    .\1.7-WebDav.ps1 -Fix     sao luu, sua muc FAIL, roi kiem tra lai
#>
[CmdletBinding()]
param([switch]$Fix)
$ErrorActionPreference = 'Stop'

function New-Row($Target, $Status, $Detail) {
  [pscustomobject]@{ Target = $Target; Status = $Status; Detail = $Detail }
}
function Show-Result($Rows) {
  foreach ($r in $Rows) {
    $color = @{ PASS = 'Green'; FAIL = 'Red'; ERROR = 'Yellow' }[$r.Status]
    if (-not $color) { $color = 'Gray' }
    Write-Host ('[{0}] {1}  {2}' -f $r.Status, $r.Target, $r.Detail) -ForegroundColor $color
  }
}

function Test-Criterion {
  if (-not (Get-Command Get-WindowsFeature -ErrorAction SilentlyContinue)) { New-Row 'Web-DAV-Publishing' 'ERROR' 'Get-WindowsFeature not available (Windows Server only)'; return }
  $f = Get-WindowsFeature -Name Web-DAV-Publishing
  if ($f.Installed) { New-Row 'Web-DAV-Publishing' 'FAIL' 'feature is installed' } else { New-Row 'Web-DAV-Publishing' 'PASS' 'feature not installed' }
}

# 1. Kiem tra
$result = @(Test-Criterion)
Show-Result $result

# 2. Sua (chi khi co -Fix va co muc FAIL)
if ($Fix -and ($result.Status -contains 'FAIL')) {
  $bk = "cis-1.7-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
  & "$env:windir\system32\inetsrv\appcmd.exe" add backup $bk | Out-Null
  Write-Host "Da sao luu. Khoi phuc: appcmd restore backup $bk" -ForegroundColor Cyan

  Uninstall-WindowsFeature -Name Web-DAV-Publishing | Out-Null

  Write-Host '--- Kiem tra lai ---'
  Show-Result @(Test-Criterion)
}
