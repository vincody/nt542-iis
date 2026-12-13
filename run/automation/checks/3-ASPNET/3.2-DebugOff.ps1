# CIS IIS 10 v1.2.1 - 3.2. Definition only: run it through ..\..\Audit.ps1 or ..\..\Remediate.ps1 -Id '3.2'
New-PropCheck -Id '3.2' -Title "Ensure 'debug' is turned off" -Level 2 -Wave 1 `
  -Filter 'system.web/compilation' -Name 'debug' -Scope 'Asp' -Good { param($v) "$v" -eq 'False' } -Want 'False' -SetValue $false
