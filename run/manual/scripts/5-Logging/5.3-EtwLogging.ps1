<#
  CIS IIS 10 v1.2.1 - 5.3. Ensure 'ETW Logging' is enabled
  Script doc lap, khong can file khac. Chay PowerShell bang quyen Administrator.

    .\5.3-EtwLogging.ps1          chi kiem tra (muc Manual: sua bang tay theo ..\..\HuongDan_CIS_IIS10.md)

  Ket qua: DONE = da dat, TODO = chua dat, REVIEW = can nguoi xem xet, N/A = khong ap dung.
#>
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
Import-Module WebAdministration
$AppHost = 'MACHINE/WEBROOT/APPHOST'

function Add-Check($Id, $Title, $Verdict, $Detail) {
  $color = @{ DONE = 'Green'; TODO = 'Red'; REVIEW = 'Cyan'; ERROR = 'Yellow' }[$Verdict]
  if (-not $color) { $color = 'Gray' }
  Write-Host ('[{0}] {1} {2}' -f $Verdict, $Id, $Title) -ForegroundColor $color
  if ($Detail) { Write-Host "       $Detail" }
}
# Doc 1 gia tri trong cau hinh IIS / ASP.NET
function Get-Cfg($Filter, $Name, $PSPath = $AppHost, $Location) {
  $p = @{ Filter = $Filter; Name = $Name; PSPath = $PSPath }
  if ($Location) { $p.Location = $Location }
  $v = Get-WebConfigurationProperty @p
  if ($null -ne $v -and $v.PSObject.Properties['Value']) { $v.Value } else { $v }
}

# 5.3 ETW logging
try {
  $fmt = "$(Get-Cfg 'system.applicationHost/sites/siteDefaults/logFile' 'logFormat')"
  $tgt = "$(Get-Cfg 'system.applicationHost/sites/siteDefaults/logFile' 'logTargetW3C')"
  if ($fmt -eq 'W3C' -and $tgt -match 'ETW' -and $tgt -match 'File') { Add-Check '5.3' 'ETW logging is enabled' 'DONE' "logFormat=$fmt logTargetW3C=$tgt" }
  else { Add-Check '5.3' 'ETW logging is enabled' 'TODO' "logFormat=$fmt logTargetW3C=$tgt (want W3C and File,ETW)" }
} catch { Add-Check '5.3' 'ETW logging is enabled' 'ERROR' $_.Exception.Message }
