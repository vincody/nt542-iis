<#
  CIS IIS 10 v1.2.1 - 5.1. Ensure Default IIS web log location is moved
  Script doc lap, khong can file khac. Chay PowerShell bang quyen Administrator.

    .\5.1-LogLocation.ps1          chi kiem tra, khong thay doi gi
    .\5.1-LogLocation.ps1 -Fix     sao luu, sua muc FAIL, roi kiem tra lai
#>
[CmdletBinding()]
param(
  [switch]$Fix,
  [string]$LogDir = 'D:\IISLogs'
)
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

function Test-Criterion {
  $sys = $env:SystemDrive
  try {
    $dir = [Environment]::ExpandEnvironmentVariables("$(Get-Cfg 'system.applicationHost/sites/siteDefaults/logFile' 'directory')")
    if ($dir.StartsWith($sys, [StringComparison]::OrdinalIgnoreCase)) { New-Row 'siteDefaults' 'FAIL' "log dir=$dir (system drive)" } else { New-Row 'siteDefaults' 'PASS' "log dir=$dir" }
    foreach ($s in @(Get-Website)) {
      $d = [Environment]::ExpandEnvironmentVariables("$($s.logFile.directory)")
      if ($d.StartsWith($sys, [StringComparison]::OrdinalIgnoreCase)) { New-Row $s.Name 'FAIL' "log dir=$d (system drive)" } else { New-Row $s.Name 'PASS' "log dir=$d" }
    }
  } catch { New-Row 'logging' 'ERROR' $_.Exception.Message }
}

# 1. Kiem tra
$result = @(Test-Criterion)
Show-Result $result

# 2. Sua (chi khi co -Fix va co muc FAIL)
if ($Fix -and ($result.Status -contains 'FAIL')) {
  $bk = "cis-5.1-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
  & "$env:windir\system32\inetsrv\appcmd.exe" add backup $bk | Out-Null
  Write-Host "Da sao luu. Khoi phuc: appcmd restore backup $bk" -ForegroundColor Cyan

  if ($LogDir.StartsWith($env:SystemDrive, [StringComparison]::OrdinalIgnoreCase)) { throw "-LogDir '$LogDir' is on the system drive" }
  New-Item -ItemType Directory -Path $LogDir -Force | Out-Null
  & icacls.exe $LogDir /inheritance:r /grant 'Administrators:(OI)(CI)F' 'SYSTEM:(OI)(CI)F' | Out-Null
  Set-Cfg 'system.applicationHost/sites/siteDefaults/logFile' 'directory' $LogDir
  foreach ($s in @(Get-Website)) {
    if ([Environment]::ExpandEnvironmentVariables("$($s.logFile.directory)").StartsWith($env:SystemDrive, [StringComparison]::OrdinalIgnoreCase)) {
      Set-ItemProperty "IIS:\Sites\$($s.Name)" -Name logFile.directory -Value $LogDir
    }
  }

  Write-Host '--- Kiem tra lai ---'
  Show-Result @(Test-Criterion)
}
