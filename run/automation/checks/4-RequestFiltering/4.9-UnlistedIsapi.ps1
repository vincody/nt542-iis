# CIS IIS 10 v1.2.1 - 4.9. Definition only: run it through ..\..\Audit.ps1 or ..\..\Remediate.ps1 -Id '4.9'
New-PropCheck -Id '4.9' -Title "Ensure 'notListedIsapisAllowed' is set to false" -Level 1 -Wave 1 `
  -Filter 'system.webServer/security/isapiCgiRestriction' -Name 'notListedIsapisAllowed' -Scope 'Server' -Good { param($v) "$v" -eq 'False' } -Want 'False' -SetValue $false
