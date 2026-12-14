<#
  CIS IIS 10 v1.2.1 - 4.6. Ensure 'HTTP Trace Method' is disabled
  Script doc lap, khong can file khac. Chay PowerShell bang quyen Administrator.

    .\4.6-TraceMethod.ps1          chi kiem tra (muc Manual: sua bang tay theo ..\..\HuongDan_CIS_IIS10.md)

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

# 4.6 TRACE verb denied
try {
  $t = @(Get-Collection 'system.webServer/security/requestFiltering/verbs' | Where-Object { $_.verb -eq 'TRACE' })
  if ($t.Count -gt 0 -and "$($t[0].allowed)" -eq 'False') { Add-Check '4.6' 'HTTP TRACE method is disabled' 'DONE' 'TRACE is denied in requestFiltering/verbs' }
  else { Add-Check '4.6' 'HTTP TRACE method is disabled' 'TODO' 'no deny rule for TRACE' }
} catch { Add-Check '4.6' 'HTTP TRACE method is disabled' 'ERROR' $_.Exception.Message }
