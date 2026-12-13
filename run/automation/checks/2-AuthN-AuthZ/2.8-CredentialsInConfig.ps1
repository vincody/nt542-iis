# CIS IIS 10 v1.2.1 - 2.8. Definition only: run it through ..\..\Audit.ps1 or ..\..\Remediate.ps1 -Id '2.8'
@{
  Id = '2.8'; Title = "Ensure 'credentials' are not stored in configuration files"; Level = 2; Wave = 2; Reboot = $false
  FixHint = 'Remove the credentials element from web.config (backup .bak)'
  Test = {
    param($c)
    foreach ($s in @(Get-HttpSites)) {
      $cfg = Get-SiteWebConfig $s
      if (-not (Test-Path $cfg)) { New-Row $s.Name 'N/A' 'no web.config'; continue }
      try {
        [xml]$x = Get-Content -Path $cfg -Raw
        if ($x.SelectSingleNode('//system.web/authentication/forms/credentials')) { New-Row $s.Name 'FAIL' 'credentials element present' }
        else { New-Row $s.Name 'PASS' 'no credentials element' }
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
      if ($n) {
        Copy-Item $cfg "$cfg.bak" -Force
        [void]$n.ParentNode.RemoveChild($n)
        $x.Save($cfg)
      }
    }
  }
}
