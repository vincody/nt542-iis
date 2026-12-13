# CIS IIS 10 v1.2.1 - 3.5. Definition only: run it through ..\..\Audit.ps1 or ..\..\Remediate.ps1 -Id '3.5'
New-PropCheck -Id '3.5' -Title 'Ensure ASP.NET stack tracing is not enabled' -Level 2 -Wave 1 `
  -Filter 'system.web/trace' -Name 'enabled' -Scope 'Asp' -Good { param($v) "$v" -eq 'False' } -Want 'False' -SetValue $false
