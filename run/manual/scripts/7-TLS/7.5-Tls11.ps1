<#
  CIS IIS 10 v1.2.1 - 7.5. Ensure TLS 1.1 is Disabled
  Script doc lap, khong can file khac. Chay PowerShell bang quyen Administrator.

    .\7.5-Tls11.ps1          chi kiem tra, khong thay doi gi
    .\7.5-Tls11.ps1 -Fix     sao luu, sua muc FAIL, roi kiem tra lai

  Sua xong phai khoi dong lai may thi moi co hieu luc.
#>
[CmdletBinding()]
param([switch]$Fix)
$ErrorActionPreference = 'Stop'
$root = 'SYSTEM\CurrentControlSet\Control\SecurityProviders\SCHANNEL'
$protocol = 'TLS 1.1'
$sides = 'Server', 'Client'
$wantEnabled = 0
$wantDisabledByDefault = 1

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
# Doc / ghi registry (dung .NET vi ten khoa co dau '/')
function Get-RegValue($Key, $Name) {
  $k = [Microsoft.Win32.Registry]::LocalMachine.OpenSubKey("$root\$Key")
  if ($null -eq $k) { return $null }
  try { $k.GetValue($Name) } finally { $k.Close() }
}
function Set-RegValue($Key, $Name, $Value) {
  $k = [Microsoft.Win32.Registry]::LocalMachine.CreateSubKey("$root\$Key")
  try { $k.SetValue($Name, [int]$Value, [Microsoft.Win32.RegistryValueKind]::DWord) } finally { $k.Close() }
}

function Test-Criterion {
  foreach ($side in $sides) {
    $enabled = Get-RegValue "Protocols\$protocol\$side" 'Enabled'
    $disabled = Get-RegValue "Protocols\$protocol\$side" 'DisabledByDefault'
    $ok = ($null -ne $enabled) -and ($enabled -eq 0) -and ($null -ne $disabled) -and ($disabled -eq $wantDisabledByDefault)
    $status = if ($ok) { 'PASS' } else { 'FAIL' }
    New-Row "$protocol\$side" $status "Enabled=$enabled DisabledByDefault=$disabled"
  }
}

# 1. Kiem tra
$result = @(Test-Criterion)
Show-Result $result

# 2. Sua (chi khi co -Fix va co muc FAIL)
if ($Fix -and ($result.Status -contains 'FAIL')) {
  $reg = Join-Path $PSScriptRoot "schannel-7.5-$(Get-Date -Format 'yyyyMMdd-HHmmss').reg"
  cmd.exe /c "reg.exe export HKLM\SYSTEM\CurrentControlSet\Control\SecurityProviders\SCHANNEL ""$reg"" /y >nul 2>&1"
  if ($LASTEXITCODE -ne 0) { throw 'Sao luu that bai, chua sua gi' }
  Write-Host "Da sao luu vao $reg" -ForegroundColor Cyan

  foreach ($side in $sides) {
    Set-RegValue "Protocols\$protocol\$side" 'Enabled' $wantEnabled
    Set-RegValue "Protocols\$protocol\$side" 'DisabledByDefault' $wantDisabledByDefault
  }

  Write-Host '--- Kiem tra lai ---'
  Show-Result @(Test-Criterion)
  Write-Host 'Can khoi dong lai may: Restart-Computer' -ForegroundColor Yellow
}
