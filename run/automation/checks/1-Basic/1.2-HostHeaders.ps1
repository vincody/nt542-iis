# CIS IIS 10 v1.2.1 - 1.2. Definition only: run it through ..\..\Audit.ps1 or ..\..\Remediate.ps1 -Id '1.2'
@{
  Id = '1.2'; Title = "Ensure 'Host headers' are on all sites"; Level = 1; Wave = 2; Reboot = $false
  FixHint = 'Set-WebBinding HostHeader on http bindings without host (use -HostMap, else <site>.<HostSuffix>)'
  Test = {
    param($c)
    foreach ($s in @(Get-HttpSites)) {
      $bad = @($s.bindings.Collection | Where-Object { $_.protocol -eq 'http' -and $_.bindingInformation.EndsWith(':') })
      if ($bad.Count -eq 0) { New-Row $s.Name 'PASS' 'all http bindings have a host header' }
      else { New-Row $s.Name 'FAIL' ('no host header: ' + (($bad | ForEach-Object { $_.bindingInformation }) -join ', ')) }
    }
  }
  Fix = {
    param($c)
    foreach ($s in @(Get-HttpSites)) {
      $bad = @($s.bindings.Collection | Where-Object { $_.protocol -eq 'http' -and $_.bindingInformation.EndsWith(':') })
      foreach ($b in $bad) {
        $h = $HostMap[$s.Name]
        if (-not $h) { $h = (($s.Name -replace '\s', '').ToLower()) + '.' + $HostSuffix }
        Set-WebBinding -Name $s.Name -BindingInformation $b.bindingInformation -PropertyName HostHeader -Value $h
      }
    }
  }
}
