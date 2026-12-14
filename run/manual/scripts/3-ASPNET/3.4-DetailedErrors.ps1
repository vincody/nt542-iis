<#
  CIS IIS 10 v1.2.1 - 3.4. Ensure IIS HTTP detailed errors are hidden from displaying remotely
  Script doc lap, khong can file khac. Chay PowerShell bang quyen Administrator.

    .\3.4-DetailedErrors.ps1          chi kiem tra, khong thay doi gi
    .\3.4-DetailedErrors.ps1 -Fix     sao luu, sua muc FAIL, roi kiem tra lai
#>
[CmdletBinding()]
param([switch]$Fix)
$ErrorActionPreference = 'Stop'
Import-Module WebAdministration
$AppHostPath = 'MACHINE/WEBROOT/APPHOST'

# Thuoc tinh can kiem tra
$filter = 'system.webServer/httpErrors'
$name = 'errorMode'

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
# Doc 1 gia tri trong cau hinh IIS / ASP.NET
function Get-Cfg($Filter, $Name, $PSPath = $AppHostPath, $Location) {
  $p = @{ Filter = $Filter; Name = $Name; PSPath = $PSPath }
  if ($Location) { $p.Location = $Location }
  $v = Get-WebConfigurationProperty @p
  if ($null -ne $v -and $v.PSObject.Properties['Value']) { $v.Value } else { $v }
}
# Cac website co HTTP hoac HTTPS
function Get-HttpSites {
  Get-Website | Where-Object { @($_.bindings.Collection | Where-Object { $_.protocol -like 'http*' }).Count -gt 0 }
}
# Cap server va tung website
function Get-IisPaths {
  [pscustomobject]@{ Name = 'SERVER'; PSPath = $AppHostPath }
  foreach ($s in @(Get-HttpSites)) { [pscustomobject]@{ Name = $s.Name; PSPath = "$AppHostPath/$($s.Name)" } }
}
# Ghi 1 gia tri vao cau hinh IIS / ASP.NET
function Set-Cfg($Filter, $Name, $Value, $PSPath = $AppHostPath, $Location) {
  $p = @{ Filter = $Filter; Name = $Name; Value = $Value; PSPath = $PSPath }
  if ($Location) { $p.Location = $Location }
  Set-WebConfigurationProperty @p | Out-Null
}

function Test-Criterion {
  foreach ($p in @(Get-IisPaths)) {
    try {
      $value = Get-Cfg $filter $name $p.PSPath
      if ("$value" -in 'DetailedLocalOnly', 'Custom') { New-Row $p.Name 'PASS' "$name=$value" }
      else { New-Row $p.Name 'FAIL' "$name=$value (yeu cau: DetailedLocalOnly or Custom)" }
    } catch { New-Row $p.Name 'ERROR' $_.Exception.Message }
  }
}

# 1. Kiem tra
$result = @(Test-Criterion)
Show-Result $result

# 2. Sua (chi khi co -Fix va co muc FAIL)
if ($Fix -and ($result.Status -contains 'FAIL')) {
  $bk = "cis-3.4-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
  & "$env:windir\system32\inetsrv\appcmd.exe" add backup $bk | Out-Null
  Write-Host "Da sao luu. Khoi phuc: appcmd restore backup $bk" -ForegroundColor Cyan

  foreach ($p in @(Get-IisPaths)) {
    $value = Get-Cfg $filter $name $p.PSPath
    if (-not ("$value" -in 'DetailedLocalOnly', 'Custom')) { Set-Cfg $filter $name 'DetailedLocalOnly' $p.PSPath }
  }

  Write-Host '--- Kiem tra lai ---'
  Show-Result @(Test-Criterion)
}
