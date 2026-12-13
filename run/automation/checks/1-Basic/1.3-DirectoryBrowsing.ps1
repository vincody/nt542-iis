# CIS IIS 10 v1.2.1 - 1.3. Definition only: run it through ..\..\Audit.ps1 or ..\..\Remediate.ps1 -Id '1.3'
New-PropCheck -Id '1.3' -Title "Ensure 'Directory browsing' is set to Disabled" -Level 1 -Wave 1 `
  -Filter 'system.webServer/directoryBrowse' -Name 'enabled' -Scope 'Iis' -Good { param($v) "$v" -eq 'False' } -Want 'False' -SetValue $false
