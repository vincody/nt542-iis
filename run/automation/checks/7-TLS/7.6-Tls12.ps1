# CIS IIS 10 v1.2.1 - 7.6. Definition only: run it through ..\..\Audit.ps1 or ..\..\Remediate.ps1 -Id '7.6'
New-SchannelCheck -Id '7.6' -Title 'Ensure TLS 1.2 is Enabled' -Level 1 -Wave 1 -Kind Proto -Protocol 'TLS 1.2' -Sides 'Server' -Enabled 1 -Dis 0
