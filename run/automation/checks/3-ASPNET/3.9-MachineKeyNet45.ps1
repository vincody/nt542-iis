# CIS IIS 10 v1.2.1 - 3.9. Definition only: run it through ..\..\Audit.ps1 or ..\..\Remediate.ps1 -Id '3.9'
New-PropCheck -Id '3.9' -Title "Ensure 'MachineKey validation method - .Net 4.5' is configured" -Level 1 -Wave 1 `
  -Filter 'system.web/machineKey' -Name 'validation' -Scope 'Root' -Good { param($v) "$v" -in 'HMACSHA256', 'HMACSHA384', 'HMACSHA512' } -Want 'HMACSHA256 or stronger' -SetValue 'HMACSHA256'
