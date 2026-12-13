# CIS IIS 10 v1.2.1 - 3.4. Definition only: run it through ..\..\Audit.ps1 or ..\..\Remediate.ps1 -Id '3.4'
New-PropCheck -Id '3.4' -Title 'Ensure IIS HTTP detailed errors are hidden from displaying remotely' -Level 1 -Wave 1 `
  -Filter 'system.webServer/httpErrors' -Name 'errorMode' -Scope 'Iis' -Good { param($v) "$v" -in 'DetailedLocalOnly', 'Custom' } -Want 'DetailedLocalOnly or Custom' -SetValue 'DetailedLocalOnly'
