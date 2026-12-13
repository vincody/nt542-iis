# CIS IIS 10 v1.2.1 - 3.8. Definition only: run it through ..\..\Audit.ps1 or ..\..\Remediate.ps1 -Id '3.8'
@{
  Id = '3.8'; Title = "Ensure 'MachineKey validation method - .Net 3.5' is configured"; Level = 2; Wave = 1; Reboot = $false
  FixHint = 'Set machineKey validation=SHA1 in the CLR 2.0 web.config (backup .bak)'
  Test = {
    param($c)
    $f = "$env:windir\Microsoft.NET\Framework64\v2.0.50727\CONFIG\web.config"
    if (-not (Test-Path $f)) { New-Row 'CLR2.0' 'N/A' '.NET 3.5 (CLR 2.0) config not found'; return }
    [xml]$x = Get-Content -Path $f -Raw
    $mk = $x.SelectSingleNode('//system.web/machineKey')
    $val = 'SHA1'
    if ($mk -and $mk.GetAttribute('validation')) { $val = $mk.GetAttribute('validation') }
    if ($val -in 'SHA1', 'AES') { New-Row 'CLR2.0' 'PASS' "validation=$val" } else { New-Row 'CLR2.0' 'FAIL' "validation=$val" }
  }
  Fix = {
    param($c)
    $f = "$env:windir\Microsoft.NET\Framework64\v2.0.50727\CONFIG\web.config"
    Copy-Item $f "$f.bak" -Force
    [xml]$x = Get-Content -Path $f -Raw
    $sw = $x.SelectSingleNode('//system.web')
    $mk = $x.SelectSingleNode('//system.web/machineKey')
    if (-not $mk) { $mk = $sw.AppendChild($x.CreateElement('machineKey')) }
    $mk.SetAttribute('validation', 'SHA1')
    $x.Save($f)
  }
}
