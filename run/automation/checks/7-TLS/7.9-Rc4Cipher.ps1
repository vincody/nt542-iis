# CIS IIS 10 v1.2.1 - 7.9. Definition only: run it through ..\..\Audit.ps1 or ..\..\Remediate.ps1 -Id '7.9'
New-SchannelCheck -Id '7.9' -Title 'Ensure RC4 Cipher Suites is Disabled' -Level 1 -Wave 2 -Kind Cipher -Ciphers 'RC4 40/128', 'RC4 56/128', 'RC4 64/128', 'RC4 128/128' -Want 'Disabled'
