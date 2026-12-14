<#
  CIS IIS 10 v1.2.1 - 3.11. Ensure X-Powered-By Header is removed
  Script doc lap, khong can file khac. Chay PowerShell bang quyen Administrator.

    .\3.11-XPoweredByHeader.ps1          chi kiem tra (muc Manual: sua bang tay theo ..\..\HuongDan_CIS_IIS10.md)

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
function Get-Collection($Filter, $PSPath = $AppHost) {
  @((Get-WebConfigurationProperty -PSPath $PSPath -Filter $Filter -Name '.').Collection)
}

# 3.11 X-Powered-By header
try {
  $h = @(Get-Collection 'system.webServer/httpProtocol/customHeaders' | Where-Object { $_.name -eq 'X-Powered-By' })
  if ($h.Count -eq 0) { Add-Check '3.11' 'X-Powered-By header removed (L2)' 'DONE' 'no X-Powered-By custom header' }
  else { Add-Check '3.11' 'X-Powered-By header removed (L2)' 'TODO' "present: $($h[0].value)" }
} catch { Add-Check '3.11' 'X-Powered-By header removed (L2)' 'ERROR' $_.Exception.Message }
