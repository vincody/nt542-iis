<#
  CIS IIS 10 v1.2.1 - 2.8. Ensure 'credentials' are not stored in configuration files
  Script doc lap, khong can file khac. Chay PowerShell bang quyen Administrator.

    .\2.8-CredentialsInConfig.ps1          chi kiem tra, khong thay doi gi
    .\2.8-CredentialsInConfig.ps1 -Fix     sao luu, sua muc FAIL, roi kiem tra lai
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
# Cac website co HTTP hoac HTTPS
function Get-HttpSites {
  Get-Website | Where-Object { @($_.bindings.Collection | Where-Object { $_.protocol -like 'http*' }).Count -gt 0 }
}
function Get-SiteWebConfig($Site) {
  Join-Path ([Environment]::ExpandEnvironmentVariables($Site.physicalPath)) 'web.config'
}

function Test-Criterion {
  foreach ($s in @(Get-HttpSites)) {
    $cfg = Get-SiteWebConfig $s
    if (-not (Test-Path $cfg)) { New-Row $s.Name 'N/A' 'no web.config'; continue }
    try {
      [xml]$x = Get-Content -Path $cfg -Raw
      if ($x.SelectSingleNode('//system.web/authentication/forms/credentials')) { New-Row $s.Name 'FAIL' 'credentials element present' }
      else { New-Row $s.Name 'PASS' 'no credentials element' }
    } catch { New-Row $s.Name 'ERROR' $_.Exception.Message }
  }
}

# 1. Kiem tra
$result = @(Test-Criterion)
Show-Result $result

# 2. Sua (chi khi co -Fix va co muc FAIL)
if ($Fix -and ($result.Status -contains 'FAIL')) {
  $bk = "cis-2.8-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
  & "$env:windir\system32\inetsrv\appcmd.exe" add backup $bk | Out-Null
  Write-Host "Da sao luu. Khoi phuc: appcmd restore backup $bk" -ForegroundColor Cyan

  foreach ($s in @(Get-HttpSites)) {
    $cfg = Get-SiteWebConfig $s
    if (-not (Test-Path $cfg)) { continue }
    [xml]$x = Get-Content -Path $cfg -Raw
    $n = $x.SelectSingleNode('//system.web/authentication/forms/credentials')
    if ($n) {
      Copy-Item $cfg "$cfg.bak" -Force
      [void]$n.ParentNode.RemoveChild($n)
      $x.Save($cfg)
    }
  }

  Write-Host '--- Kiem tra lai ---'
  Show-Result @(Test-Criterion)
}
