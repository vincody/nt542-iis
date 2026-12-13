# CIS IIS 10 v1.2.1 - 1.5. Definition only: run it through ..\..\Audit.ps1 or ..\..\Remediate.ps1 -Id '1.5'
@{
  Id = '1.5'; Title = "Ensure 'unique application pools' is set for sites"; Level = 1; Wave = 2; Reboot = $false
  FixHint = 'Create one app pool per site for sites that share a pool (first site keeps the old pool)'
  Test = {
    param($c)
    foreach ($s in @(Get-Website)) {
      $pl = "$($s.applicationPool)"
      $mates = @(Get-Website | Where-Object { "$($_.applicationPool)" -eq $pl })
      if ($mates.Count -gt 1) { New-Row $s.Name 'FAIL' "pool '$pl' shared by $($mates.Count) sites" } else { New-Row $s.Name 'PASS' "own pool '$pl'" }
    }
  }
  Fix = {
    param($c)
    $groups = @(Get-Website | Group-Object { "$($_.applicationPool)" } | Where-Object { $_.Count -gt 1 })
    foreach ($g in $groups) {
      foreach ($s in @($g.Group | Select-Object -Skip 1)) {
        if (-not (Test-Path "IIS:\AppPools\$($s.Name)")) { New-WebAppPool -Name $s.Name | Out-Null }
        Set-ItemProperty "IIS:\Sites\$($s.Name)" -Name applicationPool -Value $s.Name
      }
    }
  }
}
