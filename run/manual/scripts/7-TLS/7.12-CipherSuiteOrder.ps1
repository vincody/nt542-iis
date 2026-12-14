<#
  CIS IIS 10 v1.2.1 - 7.12. Ensure TLS Cipher Suite ordering is Configured
  Script doc lap, khong can file khac. Chay PowerShell bang quyen Administrator.

    .\7.12-CipherSuiteOrder.ps1          chi kiem tra, khong thay doi gi
    .\7.12-CipherSuiteOrder.ps1 -Fix     sao luu, sua muc FAIL, roi kiem tra lai

  Sua xong phai khoi dong lai may thi moi co hieu luc.
#>
[CmdletBinding()]
param([switch]$Fix)
$ErrorActionPreference = 'Stop'
$CipherOrder = 'TLS_AES_256_GCM_SHA384,TLS_AES_128_GCM_SHA256,TLS_ECDHE_ECDSA_WITH_AES_256_GCM_SHA384,TLS_ECDHE_ECDSA_WITH_AES_128_GCM_SHA256,TLS_ECDHE_RSA_WITH_AES_256_GCM_SHA384,TLS_ECDHE_RSA_WITH_AES_128_GCM_SHA256,TLS_ECDHE_ECDSA_WITH_AES_256_CBC_SHA384,TLS_ECDHE_ECDSA_WITH_AES_128_CBC_SHA256,TLS_ECDHE_RSA_WITH_AES_256_CBC_SHA384,TLS_ECDHE_RSA_WITH_AES_128_CBC_SHA256'
$CipherKey = 'HKLM:\SOFTWARE\Policies\Microsoft\Cryptography\Configuration\SSL\00010002'

function New-Row($Target, $Status, $Detail) {
  [pscustomobject]@{ Target = $Target; Status = $Status; Detail = $Detail }
}
function Show-Result($Rows) {
  foreach ($r in $Rows) {
    $color = @{ PASS = 'Green'; FAIL = 'Red'; ERROR = 'Yellow' }[$r.Status]
    if (-not $color) { $color = 'Gray' }
    Write-Host ('[{0}] {1}  {2}' -f $r.Status, $r.Target, $r.Detail) -ForegroundColor $color
  }
}

function Test-Criterion {
  try {
    $cur = (Get-ItemProperty -Path $CipherKey -Name 'Functions' -ErrorAction Stop).Functions
    if ($cur -eq $CipherOrder) { New-Row 'SCHANNEL' 'PASS' 'cipher suite order matches CIS' } else { New-Row 'SCHANNEL' 'FAIL' 'Functions differs from the CIS list' }
  } catch { New-Row 'SCHANNEL' 'FAIL' 'Functions value not set' }
}

# 1. Kiem tra
$result = @(Test-Criterion)
Show-Result $result

# 2. Sua (chi khi co -Fix va co muc FAIL)
if ($Fix -and ($result.Status -contains 'FAIL')) {
  # Muc nay ghi vao khoa Policies (chua co san tren may moi), muon hoan tac thi xoa gia tri Functions

  New-Item -Path $CipherKey -Force | Out-Null
  New-ItemProperty -Path $CipherKey -Name 'Functions' -Value $CipherOrder -PropertyType String -Force | Out-Null

  Write-Host '--- Kiem tra lai ---'
  Show-Result @(Test-Criterion)
  Write-Host 'Can khoi dong lai may: Restart-Computer' -ForegroundColor Yellow
}
