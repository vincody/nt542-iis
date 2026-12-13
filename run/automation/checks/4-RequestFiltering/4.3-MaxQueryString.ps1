# CIS IIS 10 v1.2.1 - 4.3. Definition only: run it through ..\..\Audit.ps1 or ..\..\Remediate.ps1 -Id '4.3'
New-PropCheck -Id '4.3' -Title "Ensure 'MaxQueryString request filter' is configured" -Level 2 -Wave 1 `
  -Filter 'system.webServer/security/requestFiltering/requestLimits' -Name 'maxQueryString' -Scope 'Iis' -Good { param($v) ([int]$v -gt 0) -and ([int]$v -le 2048) } -Want '1..2048' -SetValue 2048
