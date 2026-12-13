# CIS IIS 10 v1.2.1 - 1.6. Definition only: run it through ..\..\Audit.ps1 or ..\..\Remediate.ps1 -Id '1.6'
New-PropCheck -Id '1.6' -Title "Ensure 'application pool identity' is configured for anonymous user identity" -Level 1 -Wave 2 `
  -Filter 'system.webServer/security/authentication/anonymousAuthentication' -Name 'userName' -Scope 'Iis' `
  -Good { param($v) "$v" -eq '' } -Want 'empty' -SetValue ''
