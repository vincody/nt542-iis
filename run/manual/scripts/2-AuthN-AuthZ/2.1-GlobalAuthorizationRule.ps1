<#
  CIS IIS 10 v1.2.1 - 2.1. Ensure 'global authorization rule' is set to restrict access
  Script doc lap, khong can file khac. Chay PowerShell bang quyen Administrator.

    .\2.1-GlobalAuthorizationRule.ps1          chi kiem tra (muc Manual: sua bang tay theo ..\..\HuongDan_CIS_IIS10.md)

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

# 2.1 global authorization rule
try {
  $col = Get-Collection 'system.webServer/security/authorization'
  $allowAll = @($col | Where-Object { "$($_.accessType)" -eq 'Allow' -and "$($_.users)" -eq '*' })
  $rules = ($col | ForEach-Object { "$($_.accessType) users='$($_.users)' roles='$($_.roles)'" }) -join ' | '
  if ($allowAll.Count -eq 0) { Add-Check '2.1' 'Global authorization rule restricts access' 'DONE' $rules }
  else { Add-Check '2.1' 'Global authorization rule restricts access' 'TODO' "'Allow all users' still present. Rules: $rules" }
} catch { Add-Check '2.1' 'Global authorization rule restricts access' 'ERROR' $_.Exception.Message }
