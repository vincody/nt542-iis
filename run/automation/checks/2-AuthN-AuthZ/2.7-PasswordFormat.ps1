# CIS IIS 10 v1.2.1 - 2.7. Definition only: run it through ..\..\Audit.ps1 or ..\..\Remediate.ps1 -Id '2.7'
@{
  Id = '2.7'; Title = "Ensure 'passwordFormat' is not set to clear"; Level = 1; Wave = 1; Reboot = $false
  FixHint = 'Set passwordFormat=SHA1 in web.config (backup .bak). Existing clear-text passwords must be re-hashed by hand'
  Test = {
    param($c)
    foreach ($s in @(Get-HttpSites)) {
      $cfg = Get-SiteWebConfig $s
      if (-not (Test-Path $cfg)) { New-Row $s.Name 'N/A' 'no web.config'; continue }
      try {
        [xml]$x = Get-Content -Path $cfg -Raw
        $n = $x.SelectSingleNode('//system.web/authentication/forms/credentials')
        if ($null -eq $n) { New-Row $s.Name 'PASS' 'no credentials element' }
        elseif ($n.GetAttribute('passwordFormat') -eq 'Clear') { New-Row $s.Name 'FAIL' 'passwordFormat=Clear' }
        else { New-Row $s.Name 'PASS' "passwordFormat='$($n.GetAttribute('passwordFormat'))'" }
      } catch { New-Row $s.Name 'ERROR' $_.Exception.Message }
    }
  }
  Fix = {
    param($c)
    foreach ($s in @(Get-HttpSites)) {
      $cfg = Get-SiteWebConfig $s
      if (-not (Test-Path $cfg)) { continue }
      [xml]$x = Get-Content -Path $cfg -Raw
      $n = $x.SelectSingleNode('//system.web/authentication/forms/credentials')
      if ($n -and $n.GetAttribute('passwordFormat') -eq 'Clear') {
        Copy-Item $cfg "$cfg.bak" -Force
        $n.SetAttribute('passwordFormat', 'SHA1')
        $x.Save($cfg)
      }
    }
  }
}
