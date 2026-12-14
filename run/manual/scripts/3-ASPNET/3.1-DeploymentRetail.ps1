<#
  CIS IIS 10 v1.2.1 - 3.1. Ensure 'deployment method retail' is set
  Script doc lap, khong can file khac. Chay PowerShell bang quyen Administrator.

    .\3.1-DeploymentRetail.ps1          chi kiem tra (muc Manual: sua bang tay theo ..\..\HuongDan_CIS_IIS10.md)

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

# 3.1 deployment retail in machine.config (32 and 64 bit)
try {
  $files = @("$env:windir\Microsoft.NET\Framework64\v4.0.30319\Config\machine.config", "$env:windir\Microsoft.NET\Framework\v4.0.30319\Config\machine.config")
  $notes = @(); $allOk = $true
  foreach ($f in $files) {
    if (-not (Test-Path $f)) { $notes += "missing: $f"; continue }
    [xml]$x = Get-Content -Path $f -Raw
    $d = $x.SelectSingleNode('//system.web/deployment')
    $r = '(not set)'
    if ($d) { $r = $d.GetAttribute('retail') }
    if ($r -ne 'true') { $allOk = $false }
    $bits = '32-bit'
    if ($f -like '*Framework64*') { $bits = '64-bit' }
    $notes += "$bits machine.config retail=$r"
  }
  if ($allOk) { Add-Check '3.1' "deployment retail is set" 'DONE' ($notes -join ' | ') } else { Add-Check '3.1' "deployment retail is set" 'TODO' ($notes -join ' | ') }
} catch { Add-Check '3.1' "deployment retail is set" 'ERROR' $_.Exception.Message }
