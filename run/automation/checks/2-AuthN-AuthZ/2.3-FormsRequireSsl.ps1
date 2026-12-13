# CIS IIS 10 v1.2.1 - 2.3. Definition only: run it through ..\..\Audit.ps1 or ..\..\Remediate.ps1 -Id '2.3'
New-PropCheck -Id '2.3' -Title "Ensure 'forms authentication' require SSL" -Level 1 -Wave 2 `
  -Filter 'system.web/authentication/forms' -Name 'requireSSL' -Scope 'Asp' -Applies $IsForms `
  -Good { param($v) "$v" -eq 'True' } -Want 'True' -SetValue $true
