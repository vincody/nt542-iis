# CIS IIS 10 v1.2.1 - 3.6. Definition only: run it through ..\..\Audit.ps1 or ..\..\Remediate.ps1 -Id '3.6'
New-PropCheck -Id '3.6' -Title "Ensure 'httpcookie' mode is configured for session state" -Level 2 -Wave 1 `
  -Filter 'system.web/sessionState' -Name 'cookieless' -Scope 'Asp' -Good { param($v) "$v" -in 'UseCookies', 'False' } -Want 'UseCookies' -SetValue 'UseCookies'
