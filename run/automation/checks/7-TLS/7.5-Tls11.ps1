# CIS IIS 10 v1.2.1 - 7.5. Definition only: run it through ..\..\Audit.ps1 or ..\..\Remediate.ps1 -Id '7.5'
New-SchannelCheck -Id '7.5' -Title 'Ensure TLS 1.1 is Disabled' -Level 1 -Wave 3 -Kind Proto -Protocol 'TLS 1.1' -Sides 'Server', 'Client' -Enabled 0 -Dis 1
