<#
  CIS IIS 10 v1.2.1 - 7.1. Ensure HSTS Header is set
  Script doc lap, khong can file khac. Chay PowerShell bang quyen Administrator.

    .\7.1-Hsts.ps1          chi kiem tra (muc Manual: sua bang tay theo ..\..\HuongDan_CIS_IIS10.md)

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

# 7.1 HSTS header
try {
  $h = @(Get-Collection 'system.webServer/httpProtocol/customHeaders' | Where-Object { $_.name -eq 'Strict-Transport-Security' })
  if ($h.Count -gt 0 -and "$($h[0].value)" -match 'max-age=([1-9]\d*)') { Add-Check '7.1' 'HSTS header is set (L2)' 'DONE' "Strict-Transport-Security: $($h[0].value)" }
  else { Add-Check '7.1' 'HSTS header is set (L2)' 'TODO' 'Strict-Transport-Security header missing or max-age is 0' }
} catch { Add-Check '7.1' 'HSTS header is set (L2)' 'ERROR' $_.Exception.Message }
