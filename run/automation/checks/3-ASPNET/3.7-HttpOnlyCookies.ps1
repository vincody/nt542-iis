# CIS IIS 10 v1.2.1 - 3.7. Definition only: run it through ..\..\Audit.ps1 or ..\..\Remediate.ps1 -Id '3.7'
New-PropCheck -Id '3.7' -Title "Ensure 'cookies' are set with HttpOnly attribute" -Level 1 -Wave 1 `
  -Filter 'system.web/httpCookies' -Name 'httpOnlyCookies' -Scope 'Asp' -Good { param($v) "$v" -eq 'True' } -Want 'True' -SetValue $true
