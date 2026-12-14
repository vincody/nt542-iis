<#
  CIS IIS 10 v1.2.1 - 1.2. Ensure 'Host headers' are on all sites
  Script doc lap, khong can file khac. Chay PowerShell bang quyen Administrator.

    .\1.2-HostHeaders.ps1          chi kiem tra, khong thay doi gi
    .\1.2-HostHeaders.ps1 -Fix     sao luu, sua muc FAIL, roi kiem tra lai
#>
[CmdletBinding()]
param(
  [switch]$Fix,
  [hashtable]$HostMap = @{},
  [string]$HostSuffix = 'lab.local'
)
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
# Cac website co HTTP hoac HTTPS
function Get-HttpSites {
  Get-Website | Where-Object { @($_.bindings.Collection | Where-Object { $_.protocol -like 'http*' }).Count -gt 0 }
}

function Test-Criterion {
  foreach ($s in @(Get-HttpSites)) {
    $bad = @($s.bindings.Collection | Where-Object { $_.protocol -eq 'http' -and $_.bindingInformation.EndsWith(':') })
    if ($bad.Count -eq 0) { New-Row $s.Name 'PASS' 'all http bindings have a host header' }
    else { New-Row $s.Name 'FAIL' ('no host header: ' + (($bad | ForEach-Object { $_.bindingInformation }) -join ', ')) }
  }
}

# 1. Kiem tra
$result = @(Test-Criterion)
Show-Result $result

# 2. Sua (chi khi co -Fix va co muc FAIL)
if ($Fix -and ($result.Status -contains 'FAIL')) {
  $bk = "cis-1.2-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
  & "$env:windir\system32\inetsrv\appcmd.exe" add backup $bk | Out-Null
  Write-Host "Da sao luu. Khoi phuc: appcmd restore backup $bk" -ForegroundColor Cyan

  foreach ($s in @(Get-HttpSites)) {
    $bad = @($s.bindings.Collection | Where-Object { $_.protocol -eq 'http' -and $_.bindingInformation.EndsWith(':') })
    foreach ($b in $bad) {
      $h = $HostMap[$s.Name]
      if (-not $h) { $h = (($s.Name -replace '\s', '').ToLower()) + '.' + $HostSuffix }
      Set-WebBinding -Name $s.Name -BindingInformation $b.bindingInformation -PropertyName HostHeader -Value $h
    }
  }

  Write-Host '--- Kiem tra lai ---'
  Show-Result @(Test-Criterion)
}
