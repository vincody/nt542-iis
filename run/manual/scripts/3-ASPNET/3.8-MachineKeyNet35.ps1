<#
  CIS IIS 10 v1.2.1 - 3.8. Ensure 'MachineKey validation method - .Net 3.5' is configured
  Script doc lap, khong can file khac. Chay PowerShell bang quyen Administrator.

    .\3.8-MachineKeyNet35.ps1          chi kiem tra, khong thay doi gi
    .\3.8-MachineKeyNet35.ps1 -Fix     sao luu, sua muc FAIL, roi kiem tra lai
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
  $f = "$env:windir\Microsoft.NET\Framework64\v2.0.50727\CONFIG\web.config"
  if (-not (Test-Path $f)) { New-Row 'CLR2.0' 'N/A' '.NET 3.5 (CLR 2.0) config not found'; return }
  [xml]$x = Get-Content -Path $f -Raw
  $mk = $x.SelectSingleNode('//system.web/machineKey')
  $val = 'SHA1'
  if ($mk -and $mk.GetAttribute('validation')) { $val = $mk.GetAttribute('validation') }
  if ($val -in 'SHA1', 'AES') { New-Row 'CLR2.0' 'PASS' "validation=$val" } else { New-Row 'CLR2.0' 'FAIL' "validation=$val" }
}

# 1. Kiem tra
$result = @(Test-Criterion)
Show-Result $result

# 2. Sua (chi khi co -Fix va co muc FAIL)
if ($Fix -and ($result.Status -contains 'FAIL')) {
  $bk = "cis-3.8-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
  & "$env:windir\system32\inetsrv\appcmd.exe" add backup $bk | Out-Null
  Write-Host "Da sao luu. Khoi phuc: appcmd restore backup $bk" -ForegroundColor Cyan

  $f = "$env:windir\Microsoft.NET\Framework64\v2.0.50727\CONFIG\web.config"
  Copy-Item $f "$f.bak" -Force
  [xml]$x = Get-Content -Path $f -Raw
  $sw = $x.SelectSingleNode('//system.web')
  $mk = $x.SelectSingleNode('//system.web/machineKey')
  if (-not $mk) { $mk = $sw.AppendChild($x.CreateElement('machineKey')) }
  $mk.SetAttribute('validation', 'SHA1')
  $x.Save($f)

  Write-Host '--- Kiem tra lai ---'
  Show-Result @(Test-Criterion)
}
