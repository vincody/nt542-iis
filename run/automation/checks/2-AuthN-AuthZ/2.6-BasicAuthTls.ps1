# CIS IIS 10 v1.2.1 - 2.6. Definition only: run it through ..\..\Audit.ps1 or ..\..\Remediate.ps1 -Id '2.6'
@{
  Id = '2.6'; Title = "Ensure transport layer security for 'basic authentication' is configured"; Level = 1; Wave = 2; Reboot = $false
  FixHint = 'Set system.webServer/security/access sslFlags = Ssl for sites with Basic auth (site needs an HTTPS binding)'
  Test = {
    param($c)
    foreach ($s in @(Get-HttpSites)) {
      try {
        $basic = Get-Cfg 'system.webServer/security/authentication/basicAuthentication' 'enabled' $AppHostPath $s.Name
        if ("$basic" -ne 'True') { New-Row $s.Name 'N/A' 'Basic authentication not enabled'; continue }
        $flags = "$(Get-Cfg 'system.webServer/security/access' 'sslFlags' $AppHostPath $s.Name)"
        if (($flags -split '[,\s]+') -contains 'Ssl') { New-Row $s.Name 'PASS' "sslFlags=$flags" }
        else { New-Row $s.Name 'FAIL' "Basic enabled, sslFlags='$flags'" }
      } catch { New-Row $s.Name 'ERROR' $_.Exception.Message }
    }
  }
  Fix = {
    param($c)
    $errs = @()
    foreach ($s in @(Get-HttpSites)) {
      if ("$(Get-Cfg 'system.webServer/security/authentication/basicAuthentication' 'enabled' $AppHostPath $s.Name)" -ne 'True') { continue }
      if (-not (Get-WebBinding -Name $s.Name -Protocol https)) { $errs += "$($s.Name): no HTTPS binding, add one first"; continue }
      Set-Cfg 'system.webServer/security/access' 'sslFlags' 'Ssl' $AppHostPath $s.Name
    }
    if ($errs.Count -gt 0) { throw ($errs -join '; ') }
  }
}
