# CIS IIS 10 v1.2.1 - 7.2. Definition only: run it through ..\..\Audit.ps1 or ..\..\Remediate.ps1 -Id '7.2'
New-SchannelCheck -Id '7.2' -Title 'Ensure SSLv2 is Disabled' -Level 1 -Wave 1 -Kind Proto -Protocol 'SSL 2.0' -Sides 'Server', 'Client' -Enabled 0 -Dis 1
