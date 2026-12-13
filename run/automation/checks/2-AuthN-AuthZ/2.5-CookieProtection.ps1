# CIS IIS 10 v1.2.1 - 2.5. Definition only: run it through ..\..\Audit.ps1 or ..\..\Remediate.ps1 -Id '2.5'
New-PropCheck -Id '2.5' -Title "Ensure 'cookie protection mode' is configured for forms authentication" -Level 1 -Wave 1 `
  -Filter 'system.web/authentication/forms' -Name 'protection' -Scope 'Asp' -Applies $IsForms `
  -Good { param($v) "$v" -eq 'All' } -Want 'All' -SetValue 'All'
