<#
  CIS IIS 10 v1.2.1 - 3.12. Ensure Server Header is removed
  Script doc lap, khong can file khac. Chay PowerShell bang quyen Administrator.

    .\3.12-ServerHeader.ps1          chi kiem tra (muc Manual: sua bang tay theo ..\..\HuongDan_CIS_IIS10.md)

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

# 3.12 Server header
try {
  $v = Get-Cfg 'system.webServer/security/requestFiltering' 'removeServerHeader'
  if ("$v" -eq 'True') { Add-Check '3.12' 'Server header removed (L2)' 'DONE' 'removeServerHeader=True' }
  else { Add-Check '3.12' 'Server header removed (L2)' 'TODO' "removeServerHeader=$v" }
} catch { Add-Check '3.12' 'Server header removed (L2)' 'ERROR' $_.Exception.Message }
