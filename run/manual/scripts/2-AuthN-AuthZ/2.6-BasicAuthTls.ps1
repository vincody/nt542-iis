<#
  CIS IIS 10 v1.2.1 - 2.6. Ensure transport layer security for 'basic authentication' is configured
  Script doc lap, khong can file khac. Chay PowerShell bang quyen Administrator.

    .\2.6-BasicAuthTls.ps1          chi kiem tra, khong thay doi gi
    .\2.6-BasicAuthTls.ps1 -Fix     sao luu, sua muc FAIL, roi kiem tra lai
#>
[CmdletBinding()]
param([switch]$Fix)
$ErrorActionPreference = 'Stop'
Import-Module WebAdministration
$AppHostPath = 'MACHINE/WEBROOT/APPHOST'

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
# Ghi 1 gia tri vao cau hinh IIS / ASP.NET
function Set-Cfg($Filter, $Name, $Value, $PSPath = $AppHostPath, $Location) {
  $p = @{ Filter = $Filter; Name = $Name; Value = $Value; PSPath = $PSPath }
  if ($Location) { $p.Location = $Location }
  Set-WebConfigurationProperty @p | Out-Null
}
# Cac website co HTTP hoac HTTPS
function Get-HttpSites {
  Get-Website | Where-Object { @($_.bindings.Collection | Where-Object { $_.protocol -like 'http*' }).Count -gt 0 }
}

function Test-Criterion {
  foreach ($s in @(Get-HttpSites)) {
    try {
      $basic = Get-Cfg 'system.webServer/security/authentication/basicAuthentication' 'enabled' $AppHostPath $s.Name
      if ("$basic" -ne 'True') { New-Row $s.Name 'N/A' 'Basic authentication not enabled'; continue }
      $flags = "$(Get-Cfg 'system.webServer/security/access' 'sslFlags' $AppHostPath $s.Name)"
      if (($flags -split '[,\s]+') -contains 'Ssl') { New-Row $s.Name 'PASS' "sslFlags=$flags" }
      else { New-Row $s.Name 'FAIL' "Basic enabled, sslFlags='$flags'" }
    } catch { New-Row $s.Name 'ERROR' $_.Exception.Message }
  }
}

# 1. Kiem tra
$result = @(Test-Criterion)
Show-Result $result

# 2. Sua (chi khi co -Fix va co muc FAIL)
if ($Fix -and ($result.Status -contains 'FAIL')) {
  $bk = "cis-2.6-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
  & "$env:windir\system32\inetsrv\appcmd.exe" add backup $bk | Out-Null
  Write-Host "Da sao luu. Khoi phuc: appcmd restore backup $bk" -ForegroundColor Cyan

  $errs = @()
  foreach ($s in @(Get-HttpSites)) {
    if ("$(Get-Cfg 'system.webServer/security/authentication/basicAuthentication' 'enabled' $AppHostPath $s.Name)" -ne 'True') { continue }
    if (-not (Get-WebBinding -Name $s.Name -Protocol https)) { $errs += "$($s.Name): no HTTPS binding, add one first"; continue }
    Set-Cfg 'system.webServer/security/access' 'sslFlags' 'Ssl' $AppHostPath $s.Name
  }
  if ($errs.Count -gt 0) { throw ($errs -join '; ') }

  Write-Host '--- Kiem tra lai ---'
  Show-Result @(Test-Criterion)
}
