<#
  CIS IIS 10 v1.2.1 - 6.1. Ensure FTP requests are encrypted
  Script doc lap, khong can file khac. Chay PowerShell bang quyen Administrator.

    .\6.1-FtpEncryption.ps1          chi kiem tra (muc Manual: sua bang tay theo ..\..\HuongDan_CIS_IIS10.md)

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

# 6.1 FTP requests encrypted
try {
  if ($hasFeatureCmd -and -not (Get-WindowsFeature -Name Web-Ftp-Server).Installed) { Add-Check '6.1' 'FTP requests are encrypted' 'N/A' 'FTP Server role service not installed' }
  else {
    $f = 'system.applicationHost/sites/siteDefaults/ftpServer/security/ssl'
    $c = "$(Get-Cfg $f 'controlChannelPolicy')"; $d = "$(Get-Cfg $f 'dataChannelPolicy')"
    if ($c -eq 'SslRequire' -and $d -eq 'SslRequire') { Add-Check '6.1' 'FTP requests are encrypted' 'DONE' "control=$c data=$d" }
    else { Add-Check '6.1' 'FTP requests are encrypted' 'TODO' "control=$c data=$d (want SslRequire for both)" }
  }
} catch { Add-Check '6.1' 'FTP requests are encrypted' 'ERROR' $_.Exception.Message }
