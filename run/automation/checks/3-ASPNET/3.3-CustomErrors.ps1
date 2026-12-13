# CIS IIS 10 v1.2.1 - 3.3. Definition only: run it through ..\..\Audit.ps1 or ..\..\Remediate.ps1 -Id '3.3'
New-PropCheck -Id '3.3' -Title 'Ensure custom error messages are not off' -Level 2 -Wave 1 `
  -Filter 'system.web/customErrors' -Name 'mode' -Scope 'Asp' -Good { param($v) "$v" -in 'On', 'RemoteOnly' } -Want 'On or RemoteOnly' -SetValue 'RemoteOnly'
