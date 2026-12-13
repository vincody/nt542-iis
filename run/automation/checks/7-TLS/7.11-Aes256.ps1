# CIS IIS 10 v1.2.1 - 7.11. Definition only: run it through ..\..\Audit.ps1 or ..\..\Remediate.ps1 -Id '7.11'
New-SchannelCheck -Id '7.11' -Title 'Ensure AES 256/256 Cipher Suite is Enabled' -Level 1 -Wave 1 -Kind Cipher -Ciphers 'AES 256/256' -Want 'Enabled'
