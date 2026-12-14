<#
  CIS IIS 10 v1.2.1 - 4.11. Ensure 'Dynamic IP Address Restrictions' is enabled
  Script doc lap, khong can file khac. Chay PowerShell bang quyen Administrator.

    .\4.11-DynamicIpRestrictions.ps1          chi kiem tra (muc Manual: sua bang tay theo ..\..\HuongDan_CIS_IIS10.md)

  Ket qua: DONE = da dat, TODO = chua dat, REVIEW = can nguoi xem xet, N/A = khong ap dung.
#>
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
Import-Module WebAdministration
$AppHost = 'MACHINE/WEBROOT/APPHOST'
$hasFeatureCmd = [bool](Get-Command Get-WindowsFeature -ErrorAction SilentlyContinue)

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

# 4.11 Dynamic IP Address Restrictions
try {
  if ($hasFeatureCmd -and -not (Get-WindowsFeature -Name Web-IP-Security).Installed) {
    Add-Check '4.11' 'Dynamic IP Address Restrictions enabled' 'TODO' 'IP and Domain Restrictions role service (Web-IP-Security) is not installed'
  } else {
    $f = 'system.webServer/security/dynamicIpSecurity/denyByConcurrentRequests'
    $en = Get-Cfg $f 'enabled'
    $mx = Get-Cfg $f 'maxConcurrentRequests'
    if ("$en" -eq 'True') { Add-Check '4.11' 'Dynamic IP Address Restrictions enabled' 'DONE' "denyByConcurrentRequests enabled, max=$mx. Also prove it by triggering a block" }
    else { Add-Check '4.11' 'Dynamic IP Address Restrictions enabled' 'TODO' "denyByConcurrentRequests enabled=$en" }
  }
} catch { Add-Check '4.11' 'Dynamic IP Address Restrictions enabled' 'ERROR' $_.Exception.Message }
