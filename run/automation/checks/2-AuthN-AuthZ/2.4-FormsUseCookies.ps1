# CIS IIS 10 v1.2.1 - 2.4. Definition only: run it through ..\..\Audit.ps1 or ..\..\Remediate.ps1 -Id '2.4'
New-PropCheck -Id '2.4' -Title "Ensure 'forms authentication' is set to use cookies" -Level 2 -Wave 1 `
  -Filter 'system.web/authentication/forms' -Name 'cookieless' -Scope 'Asp' -Applies $IsForms `
  -Good { param($v) "$v" -eq 'UseCookies' } -Want 'UseCookies' -SetValue 'UseCookies'
