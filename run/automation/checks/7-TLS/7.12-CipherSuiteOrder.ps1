# CIS IIS 10 v1.2.1 - 7.12. Definition only: run it through ..\..\Audit.ps1 or ..\..\Remediate.ps1 -Id '7.12'
$CipherOrder = 'TLS_AES_256_GCM_SHA384,TLS_AES_128_GCM_SHA256,TLS_ECDHE_ECDSA_WITH_AES_256_GCM_SHA384,TLS_ECDHE_ECDSA_WITH_AES_128_GCM_SHA256,TLS_ECDHE_RSA_WITH_AES_256_GCM_SHA384,TLS_ECDHE_RSA_WITH_AES_128_GCM_SHA256,TLS_ECDHE_ECDSA_WITH_AES_256_CBC_SHA384,TLS_ECDHE_ECDSA_WITH_AES_128_CBC_SHA256,TLS_ECDHE_RSA_WITH_AES_256_CBC_SHA384,TLS_ECDHE_RSA_WITH_AES_128_CBC_SHA256'
$CipherKey = 'HKLM:\SOFTWARE\Policies\Microsoft\Cryptography\Configuration\SSL\00010002'
@{
  Id = '7.12'; Title = 'Ensure TLS Cipher Suite ordering is Configured'; Level = 2; Wave = 2; Reboot = $true
  FixHint = 'Write the CIS cipher suite list to HKLM\SOFTWARE\Policies\Microsoft\Cryptography\Configuration\SSL\00010002 (reboot needed)'
  Test = {
    param($c)
    try {
      $cur = (Get-ItemProperty -Path $CipherKey -Name 'Functions' -ErrorAction Stop).Functions
      if ($cur -eq $CipherOrder) { New-Row 'SCHANNEL' 'PASS' 'cipher suite order matches CIS' } else { New-Row 'SCHANNEL' 'FAIL' 'Functions differs from the CIS list' }
    } catch { New-Row 'SCHANNEL' 'FAIL' 'Functions value not set' }
  }
  Fix = {
    param($c)
    New-Item -Path $CipherKey -Force | Out-Null
    New-ItemProperty -Path $CipherKey -Name 'Functions' -Value $CipherOrder -PropertyType String -Force | Out-Null
  }
}
