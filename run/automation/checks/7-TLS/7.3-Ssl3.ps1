# CIS IIS 10 v1.2.1 - 7.3. Definition only: run it through ..\..\Audit.ps1 or ..\..\Remediate.ps1 -Id '7.3'
New-SchannelCheck -Id '7.3' -Title 'Ensure SSLv3 is Disabled' -Level 1 -Wave 1 -Kind Proto -Protocol 'SSL 3.0' -Sides 'Server', 'Client' -Enabled 0 -Dis 1
