# CIS IIS 10 v1.2.1 - 4.4. Definition only: run it through ..\..\Audit.ps1 or ..\..\Remediate.ps1 -Id '4.4'
New-PropCheck -Id '4.4' -Title 'Ensure non-ASCII characters in URLs are not allowed' -Level 2 -Wave 2 `
  -Filter 'system.webServer/security/requestFiltering' -Name 'allowHighBitCharacters' -Scope 'Iis' -Good { param($v) "$v" -eq 'False' } -Want 'False' -SetValue $false
