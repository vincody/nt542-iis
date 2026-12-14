<#
  CIS IIS 10 v1.2.1 - 6.2. Ensure FTP Logon attempt restrictions is enabled
  Script doc lap, khong can file khac. Chay PowerShell bang quyen Administrator.

    .\6.2-FtpLogonRestrictions.ps1          chi kiem tra (muc Manual: sua bang tay theo ..\..\HuongDan_CIS_IIS10.md)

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

# 6.2 FTP logon attempt restrictions
try {
  if ($hasFeatureCmd -and -not (Get-WindowsFeature -Name Web-Ftp-Server).Installed) { Add-Check '6.2' 'FTP logon attempt restrictions enabled' 'N/A' 'FTP Server role service not installed' }
  else {
    $v = Get-Cfg 'system.ftpServer/security/authentication/denyByFailure' 'enabled'
    if ("$v" -eq 'True') { Add-Check '6.2' 'FTP logon attempt restrictions enabled' 'DONE' 'denyByFailure enabled=True' }
    else { Add-Check '6.2' 'FTP logon attempt restrictions enabled' 'TODO' "denyByFailure enabled=$v" }
  }
} catch { Add-Check '6.2' 'FTP logon attempt restrictions enabled' 'ERROR' $_.Exception.Message }
