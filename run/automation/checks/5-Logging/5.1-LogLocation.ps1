# CIS IIS 10 v1.2.1 - 5.1. Definition only: run it through ..\..\Audit.ps1 or ..\..\Remediate.ps1 -Id '5.1'
@{
  Id = '5.1'; Title = 'Ensure Default IIS web log location is moved'; Level = 1; Wave = 2; Reboot = $false
  FixHint = 'Create -LogDir, restrict ACL to Administrators+SYSTEM, point siteDefaults (and sites on the system drive) to it'
  Test = {
    param($c)
    $sys = $env:SystemDrive
    try {
      $dir = [Environment]::ExpandEnvironmentVariables("$(Get-Cfg 'system.applicationHost/sites/siteDefaults/logFile' 'directory')")
      if ($dir.StartsWith($sys, [StringComparison]::OrdinalIgnoreCase)) { New-Row 'siteDefaults' 'FAIL' "log dir=$dir (system drive)" } else { New-Row 'siteDefaults' 'PASS' "log dir=$dir" }
      foreach ($s in @(Get-Website)) {
        $d = [Environment]::ExpandEnvironmentVariables("$($s.logFile.directory)")
        if ($d.StartsWith($sys, [StringComparison]::OrdinalIgnoreCase)) { New-Row $s.Name 'FAIL' "log dir=$d (system drive)" } else { New-Row $s.Name 'PASS' "log dir=$d" }
      }
    } catch { New-Row 'logging' 'ERROR' $_.Exception.Message }
  }
  Fix = {
    param($c)
    if ($LogDir.StartsWith($env:SystemDrive, [StringComparison]::OrdinalIgnoreCase)) { throw "-LogDir '$LogDir' is on the system drive" }
    New-Item -ItemType Directory -Path $LogDir -Force | Out-Null
    & icacls.exe $LogDir /inheritance:r /grant 'Administrators:(OI)(CI)F' 'SYSTEM:(OI)(CI)F' | Out-Null
    Set-Cfg 'system.applicationHost/sites/siteDefaults/logFile' 'directory' $LogDir
    foreach ($s in @(Get-Website)) {
      if ([Environment]::ExpandEnvironmentVariables("$($s.logFile.directory)").StartsWith($env:SystemDrive, [StringComparison]::OrdinalIgnoreCase)) {
        Set-ItemProperty "IIS:\Sites\$($s.Name)" -Name logFile.directory -Value $LogDir
      }
    }
  }
}
