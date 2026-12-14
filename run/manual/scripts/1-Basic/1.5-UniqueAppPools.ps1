<#
  CIS IIS 10 v1.2.1 - 1.5. Ensure 'unique application pools' is set for sites
  Script doc lap, khong can file khac. Chay PowerShell bang quyen Administrator.

    .\1.5-UniqueAppPools.ps1          chi kiem tra, khong thay doi gi
    .\1.5-UniqueAppPools.ps1 -Fix     sao luu, sua muc FAIL, roi kiem tra lai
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
  foreach ($s in @(Get-Website)) {
    $pl = "$($s.applicationPool)"
    $mates = @(Get-Website | Where-Object { "$($_.applicationPool)" -eq $pl })
    if ($mates.Count -gt 1) { New-Row $s.Name 'FAIL' "pool '$pl' shared by $($mates.Count) sites" } else { New-Row $s.Name 'PASS' "own pool '$pl'" }
  }
}

# 1. Kiem tra
$result = @(Test-Criterion)
Show-Result $result

# 2. Sua (chi khi co -Fix va co muc FAIL)
if ($Fix -and ($result.Status -contains 'FAIL')) {
  $bk = "cis-1.5-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
  & "$env:windir\system32\inetsrv\appcmd.exe" add backup $bk | Out-Null
  Write-Host "Da sao luu. Khoi phuc: appcmd restore backup $bk" -ForegroundColor Cyan

  $groups = @(Get-Website | Group-Object { "$($_.applicationPool)" } | Where-Object { $_.Count -gt 1 })
  foreach ($g in $groups) {
    foreach ($s in @($g.Group | Select-Object -Skip 1)) {
      if (-not (Test-Path "IIS:\AppPools\$($s.Name)")) { New-WebAppPool -Name $s.Name | Out-Null }
      Set-ItemProperty "IIS:\Sites\$($s.Name)" -Name applicationPool -Value $s.Name
    }
  }

  Write-Host '--- Kiem tra lai ---'
  Show-Result @(Test-Criterion)
}
