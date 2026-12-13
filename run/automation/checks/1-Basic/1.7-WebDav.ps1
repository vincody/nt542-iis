# CIS IIS 10 v1.2.1 - 1.7. Definition only: run it through ..\..\Audit.ps1 or ..\..\Remediate.ps1 -Id '1.7'
@{
  Id = '1.7'; Title = "Ensure 'WebDav' feature is disabled"; Level = 1; Wave = 1; Reboot = $false
  FixHint = 'Uninstall-WindowsFeature Web-DAV-Publishing'
  Test = {
    param($c)
    if (-not (Get-Command Get-WindowsFeature -ErrorAction SilentlyContinue)) { New-Row 'Web-DAV-Publishing' 'ERROR' 'Get-WindowsFeature not available (Windows Server only)'; return }
    $f = Get-WindowsFeature -Name Web-DAV-Publishing
    if ($f.Installed) { New-Row 'Web-DAV-Publishing' 'FAIL' 'feature is installed' } else { New-Row 'Web-DAV-Publishing' 'PASS' 'feature not installed' }
  }
  Fix = { param($c) Uninstall-WindowsFeature -Name Web-DAV-Publishing | Out-Null }
}
