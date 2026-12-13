# CIS IIS 10 v1.2.1 - 1.4. Definition only: run it through ..\..\Audit.ps1 or ..\..\Remediate.ps1 -Id '1.4'
@{
  Id = '1.4'; Title = "Ensure 'application pool identity' is configured for all application pools"; Level = 1; Wave = 2; Reboot = $false
  FixHint = 'Set processModel.identityType = ApplicationPoolIdentity on every pool'
  Test = {
    param($c)
    foreach ($pool in @(Get-ChildItem IIS:\AppPools)) {
      $t = "$($pool.processModel.identityType)"
      if ($t -eq 'ApplicationPoolIdentity') { New-Row $pool.Name 'PASS' $t } else { New-Row $pool.Name 'FAIL' "identityType=$t" }
    }
  }
  Fix = {
    param($c)
    foreach ($pool in @(Get-ChildItem IIS:\AppPools)) {
      if ("$($pool.processModel.identityType)" -ne 'ApplicationPoolIdentity') {
        Set-ItemProperty "IIS:\AppPools\$($pool.Name)" -Name processModel.identityType -Value ApplicationPoolIdentity
      }
    }
  }
}
