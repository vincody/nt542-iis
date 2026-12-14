<#
  CIS IIS 10 v1.2.1 - 4.7. Ensure Unlisted File Extensions are not allowed
  Script doc lap, khong can file khac. Chay PowerShell bang quyen Administrator.

    .\4.7-UnlistedExtensions.ps1          chi kiem tra, khong thay doi gi
    .\4.7-UnlistedExtensions.ps1 -Fix     sao luu, sua muc FAIL, roi kiem tra lai
#>
[CmdletBinding()]
param(
  [switch]$Fix,
  [string[]]$AllowedExtensions = @('.', '.html', '.htm', '.css', '.js', '.png', '.jpg', '.jpeg', '.gif', '.ico', '.svg', '.txt', '.woff', '.woff2', '.aspx', '.asp')
)
$ErrorActionPreference = 'Stop'
Import-Module WebAdministration
$AppHostPath = 'MACHINE/WEBROOT/APPHOST'

# Thuoc tinh can kiem tra
$filter = 'system.webServer/security/requestFiltering/fileExtensions'
$name = 'allowUnlisted'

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
      if ("$value" -eq 'False') { New-Row $p.Name 'PASS' "$name=$value" }
      else { New-Row $p.Name 'FAIL' "$name=$value (yeu cau: False)" }
    } catch { New-Row $p.Name 'ERROR' $_.Exception.Message }
  }
}

# 1. Kiem tra
$result = @(Test-Criterion)
Show-Result $result

# 2. Sua (chi khi co -Fix va co muc FAIL)
if ($Fix -and ($result.Status -contains 'FAIL')) {
  $bk = "cis-4.7-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
  & "$env:windir\system32\inetsrv\appcmd.exe" add backup $bk | Out-Null
  Write-Host "Da sao luu. Khoi phuc: appcmd restore backup $bk" -ForegroundColor Cyan

  $f = 'system.webServer/security/requestFiltering/fileExtensions'
  foreach ($ext in $AllowedExtensions) {
    $e = Get-WebConfiguration -PSPath $AppHostPath -Filter "$f/add[@fileExtension='$ext']"
    if ($e) { Set-WebConfigurationProperty -PSPath $AppHostPath -Filter "$f/add[@fileExtension='$ext']" -Name allowed -Value $true }
    else { Add-WebConfigurationProperty -PSPath $AppHostPath -Filter $f -Name '.' -Value @{ fileExtension = $ext; allowed = $true } }
  }
  foreach ($p in @(Get-IisPaths)) {
    if ("$(Get-Cfg $filter $name $p.PSPath)" -ne 'False') { Set-Cfg $filter $name $false $p.PSPath }
  }

  Write-Host '--- Kiem tra lai ---'
  Show-Result @(Test-Criterion)
}
