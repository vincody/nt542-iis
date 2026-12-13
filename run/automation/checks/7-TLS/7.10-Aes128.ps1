# CIS IIS 10 v1.2.1 - 7.10. Definition only: run it through ..\..\Audit.ps1 or ..\..\Remediate.ps1 -Id '7.10'
New-SchannelCheck -Id '7.10' -Title 'Ensure AES 128/128 Cipher Suite is Disabled' -Level 1 -Wave 2 -Kind Cipher -Ciphers 'AES 128/128' -Want 'Disabled'
