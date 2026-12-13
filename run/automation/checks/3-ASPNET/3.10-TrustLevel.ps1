# CIS IIS 10 v1.2.1 - 3.10. Definition only: run it through ..\..\Audit.ps1 or ..\..\Remediate.ps1 -Id '3.10'
New-PropCheck -Id '3.10' -Title 'Ensure global .NET trust level is configured' -Level 1 -Wave 3 `
  -Filter 'system.web/trust' -Name 'level' -Scope 'Root' -Good { param($v) "$v" -in 'Medium', 'Low', 'Minimal' } -Want 'Medium or lower' -SetValue 'Medium'
