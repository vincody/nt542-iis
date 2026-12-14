<#
  CIS IIS 10 v1.2.1 - 5.2. Ensure Advanced IIS logging is enabled
  Script doc lap, khong can file khac. Chay PowerShell bang quyen Administrator.

    .\5.2-AdvancedLogging.ps1          chi kiem tra, khong thay doi gi
    .\5.2-AdvancedLogging.ps1 -Fix     sao luu, sua muc FAIL, roi kiem tra lai
#>
[CmdletBinding()]
param([switch]$Fix)
$ErrorActionPreference = 'Stop'
Import-Module WebAdministration
$AppHostPath = 'MACHINE/WEBROOT/APPHOST'
$AdvFields = 'Date,Time,ClientIP,UserName,SiteName,ComputerName,ServerIP,Method,UriStem,UriQuery,HttpStatus,Win32Status,BytesSent,BytesRecv,TimeTaken,ServerPort,UserAgent,Cookie,Referer,ProtocolVersion,Host,HttpSubStatus'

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
  $need = 'Date', 'Time', 'ClientIP', 'UserName', 'Method', 'UriStem', 'UriQuery', 'HttpStatus', 'Win32Status', 'BytesSent', 'BytesRecv', 'TimeTaken', 'ServerPort', 'UserAgent', 'Referer', 'Host', 'HttpSubStatus'
  try {
    $fmt = "$(Get-Cfg 'system.applicationHost/sites/siteDefaults/logFile' 'logFormat')"
    $flags = "$(Get-Cfg 'system.applicationHost/sites/siteDefaults/logFile' 'logExtFileFlags')"
    $have = @($flags -split '[,\s]+' | Where-Object { $_ })
    $miss = @($need | Where-Object { $_ -notin $have })
    $mod = @(Get-WebGlobalModule | Where-Object { $_.Name -match 'Advanced.?Logging' })
    $note = 'Advanced Logging module not installed'
    if ($mod.Count -gt 0) { $note = 'Advanced Logging module present' }
    if ($fmt -eq 'W3C' -and $miss.Count -eq 0) { New-Row 'siteDefaults' 'PASS' "W3C with all recommended fields; $note" }
    else { New-Row 'siteDefaults' 'FAIL' "format=$fmt, missing: $($miss -join ', '); $note" }
  } catch { New-Row 'siteDefaults' 'ERROR' $_.Exception.Message }
}

# 1. Kiem tra
$result = @(Test-Criterion)
Show-Result $result

# 2. Sua (chi khi co -Fix va co muc FAIL)
if ($Fix -and ($result.Status -contains 'FAIL')) {
  $bk = "cis-5.2-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
  & "$env:windir\system32\inetsrv\appcmd.exe" add backup $bk | Out-Null
  Write-Host "Da sao luu. Khoi phuc: appcmd restore backup $bk" -ForegroundColor Cyan

  Set-Cfg 'system.applicationHost/sites/siteDefaults/logFile' 'logFormat' 'W3C'
  Set-Cfg 'system.applicationHost/sites/siteDefaults/logFile' 'logExtFileFlags' $AdvFields

  Write-Host '--- Kiem tra lai ---'
  Show-Result @(Test-Criterion)
}
