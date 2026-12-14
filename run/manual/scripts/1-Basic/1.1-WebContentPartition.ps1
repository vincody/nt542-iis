<#
  CIS IIS 10 v1.2.1 - 1.1. Ensure 'Web content' is on non-system partition
  Script doc lap, khong can file khac. Chay PowerShell bang quyen Administrator.

    .\1.1-WebContentPartition.ps1          chi kiem tra (muc Manual: sua bang tay theo ..\..\HuongDan_CIS_IIS10.md)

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

# 1.1 web content not on the system drive
try {
  $sys = $env:SystemDrive
  $bad = @(Get-Website | Where-Object { [Environment]::ExpandEnvironmentVariables($_.physicalPath).StartsWith($sys, [StringComparison]::OrdinalIgnoreCase) } | ForEach-Object { "$($_.Name)=$($_.physicalPath)" })
  if ($bad.Count -eq 0) { Add-Check '1.1' 'Web content is on non-system partition' 'DONE' 'no site is mapped to the system drive' }
  else { Add-Check '1.1' 'Web content is on non-system partition' 'TODO' ('on system drive: ' + ($bad -join '; ')) }
} catch { Add-Check '1.1' 'Web content is on non-system partition' 'ERROR' $_.Exception.Message }
