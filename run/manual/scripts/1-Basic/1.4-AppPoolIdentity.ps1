<#
  CIS IIS 10 v1.2.1 - 1.4. Ensure 'application pool identity' is configured for all application pools
  Script doc lap, khong can file khac. Chay PowerShell bang quyen Administrator.

    .\1.4-AppPoolIdentity.ps1          chi kiem tra, khong thay doi gi
    .\1.4-AppPoolIdentity.ps1 -Fix     sao luu, sua muc FAIL, roi kiem tra lai
#>
[CmdletBinding()]
param([switch]$Fix)
$ErrorActionPreference = 'Stop'
Import-Module WebAdministration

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
  foreach ($pool in @(Get-ChildItem IIS:\AppPools)) {
    $t = "$($pool.processModel.identityType)"
    if ($t -eq 'ApplicationPoolIdentity') { New-Row $pool.Name 'PASS' $t } else { New-Row $pool.Name 'FAIL' "identityType=$t" }
  }
}

# 1. Kiem tra
$result = @(Test-Criterion)
Show-Result $result

# 2. Sua (chi khi co -Fix va co muc FAIL)
if ($Fix -and ($result.Status -contains 'FAIL')) {
  $bk = "cis-1.4-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
  & "$env:windir\system32\inetsrv\appcmd.exe" add backup $bk | Out-Null
  Write-Host "Da sao luu. Khoi phuc: appcmd restore backup $bk" -ForegroundColor Cyan

  foreach ($pool in @(Get-ChildItem IIS:\AppPools)) {
    if ("$($pool.processModel.identityType)" -ne 'ApplicationPoolIdentity') {
      Set-ItemProperty "IIS:\AppPools\$($pool.Name)" -Name processModel.identityType -Value ApplicationPoolIdentity
    }
  }

  Write-Host '--- Kiem tra lai ---'
  Show-Result @(Test-Criterion)
}
