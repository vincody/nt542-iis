# CIS IIS 10 v1.2.1 - 5.2. Definition only: run it through ..\..\Audit.ps1 or ..\..\Remediate.ps1 -Id '5.2'
$AdvFields = 'Date,Time,ClientIP,UserName,SiteName,ComputerName,ServerIP,Method,UriStem,UriQuery,HttpStatus,Win32Status,BytesSent,BytesRecv,TimeTaken,ServerPort,UserAgent,Cookie,Referer,ProtocolVersion,Host,HttpSubStatus'
@{
  Id = '5.2'; Title = 'Ensure Advanced IIS logging is enabled'; Level = 1; Wave = 2; Reboot = $false
  FixHint = 'Set W3C format and the recommended log fields (CIS "Select Fields" step). The separate Advanced Logging module is NOT installed by this script'
  Test = {
    param($c)
    $need = 'Date', 'Time', 'ClientIP', 'UserName', 'Method', 'UriStem', 'UriQuery', 'HttpStatus', 'Win32Status', 'BytesSent', 'BytesRecv', 'TimeTaken', 'ServerPort', 'UserAgent', 'Referer', 'Host', 'HttpSubStatus'
    try {
      $fmt = "$(Get-Cfg 'system.applicationHost/sites/siteDefaults/logFile' 'logFormat')"
      $flags = "$(Get-Cfg 'system.applicationHost/sites/siteDefaults/logFile' 'logExtFileFlags')"
      $have = @($flags -split '[,\s]+' | Where-Object { $_ })
      $miss = @($need | Where-Object { $_ -notin $have })
      $mod = @(Get-WebGlobalModule | Where-Object { $_.Name -match 'Advanced.?Logging' })
      $note = 'Advanced Logging module not installed'
      if ($mod.Count -gt 0) { $note = 'Advanced Logging module present' }
      if ($fmt -eq 'W3C' -and $miss.Count -eq 0) { New-Row 'siteDefaults' 'PASS' "W3C with all recommended fields; $note" }
      else { New-Row 'siteDefaults' 'FAIL' "format=$fmt, missing: $($miss -join ', '); $note" }
    } catch { New-Row 'siteDefaults' 'ERROR' $_.Exception.Message }
  }
  Fix = {
    param($c)
    Set-Cfg 'system.applicationHost/sites/siteDefaults/logFile' 'logFormat' 'W3C'
    Set-Cfg 'system.applicationHost/sites/siteDefaults/logFile' 'logExtFileFlags' $AdvFields
  }
}
