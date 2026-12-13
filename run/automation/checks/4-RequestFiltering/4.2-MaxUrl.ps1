# CIS IIS 10 v1.2.1 - 4.2. Definition only: run it through ..\..\Audit.ps1 or ..\..\Remediate.ps1 -Id '4.2'
New-PropCheck -Id '4.2' -Title "Ensure 'maxURL request filter' is configured" -Level 2 -Wave 1 `
  -Filter 'system.webServer/security/requestFiltering/requestLimits' -Name 'maxUrl' -Scope 'Iis' -Good { param($v) ([int]$v -gt 0) -and ([int]$v -le 4096) } -Want '1..4096' -SetValue 4096
