<#
  CIS IIS 10 v1.2.1 - 2.2. Ensure access to sensitive site features is restricted to authenticated principals only
  Script doc lap, khong can file khac. Chay PowerShell bang quyen Administrator.

    .\2.2-SensitiveFeatures.ps1          chi kiem tra (muc Manual: sua bang tay theo ..\..\HuongDan_CIS_IIS10.md)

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

# 2.2 authentication modules per site (judgement)
try {
  $lines = @()
  foreach ($s in @(Get-Website | Where-Object { @($_.bindings.Collection | Where-Object { $_.protocol -like 'http*' }).Count -gt 0 })) {
    $on = @()
    foreach ($m in 'anonymousAuthentication', 'basicAuthentication', 'windowsAuthentication', 'digestAuthentication') {
      if ("$(Get-Cfg "system.webServer/security/authentication/$m" 'enabled' $AppHost $s.Name)" -eq 'True') { $on += $m.Replace('Authentication', '') }
    }
    $lines += "$($s.Name): $($on -join ', ')"
  }
  Add-Check '2.2' 'Sensitive features require authenticated users' 'REVIEW' ($lines -join ' | ')
} catch { Add-Check '2.2' 'Sensitive features require authenticated users' 'ERROR' $_.Exception.Message }
