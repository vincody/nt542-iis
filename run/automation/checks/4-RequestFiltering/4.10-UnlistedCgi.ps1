# CIS IIS 10 v1.2.1 - 4.10. Definition only: run it through ..\..\Audit.ps1 or ..\..\Remediate.ps1 -Id '4.10'
New-PropCheck -Id '4.10' -Title "Ensure 'notListedCgisAllowed' is set to false" -Level 1 -Wave 1 `
  -Filter 'system.webServer/security/isapiCgiRestriction' -Name 'notListedCgisAllowed' -Scope 'Server' -Good { param($v) "$v" -eq 'False' } -Want 'False' -SetValue $false
