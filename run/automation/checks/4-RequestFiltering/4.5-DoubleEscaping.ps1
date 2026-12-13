# CIS IIS 10 v1.2.1 - 4.5. Definition only: run it through ..\..\Audit.ps1 or ..\..\Remediate.ps1 -Id '4.5'
New-PropCheck -Id '4.5' -Title 'Ensure Double-Encoded requests will be rejected' -Level 1 -Wave 2 `
  -Filter 'system.webServer/security/requestFiltering' -Name 'allowDoubleEscaping' -Scope 'Iis' -Good { param($v) "$v" -eq 'False' } -Want 'False' -SetValue $false
