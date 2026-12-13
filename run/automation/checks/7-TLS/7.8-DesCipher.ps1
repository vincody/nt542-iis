# CIS IIS 10 v1.2.1 - 7.8. Definition only: run it through ..\..\Audit.ps1 or ..\..\Remediate.ps1 -Id '7.8'
New-SchannelCheck -Id '7.8' -Title 'Ensure DES Cipher Suites is Disabled' -Level 1 -Wave 1 -Kind Cipher -Ciphers 'DES 56/56' -Want 'Disabled'
