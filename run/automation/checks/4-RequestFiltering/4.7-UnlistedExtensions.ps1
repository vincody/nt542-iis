# CIS IIS 10 v1.2.1 - 4.7. Definition only: run it through ..\..\Audit.ps1 or ..\..\Remediate.ps1 -Id '4.7'
$check = New-PropCheck -Id '4.7' -Title 'Ensure Unlisted File Extensions are not allowed' -Level 1 -Wave 3 `
  -Filter 'system.webServer/security/requestFiltering/fileExtensions' -Name 'allowUnlisted' -Scope 'Iis' `
  -Good { param($v) "$v" -eq 'False' } -Want 'False' -SetValue $false `
  -Fix {
    param($c)
    $f = 'system.webServer/security/requestFiltering/fileExtensions'
    foreach ($ext in $AllowedExtensions) {
      $e = Get-WebConfiguration -PSPath $AppHostPath -Filter "$f/add[@fileExtension='$ext']"
      if ($e) { Set-WebConfigurationProperty -PSPath $AppHostPath -Filter "$f/add[@fileExtension='$ext']" -Name allowed -Value $true }
      else { Add-WebConfigurationProperty -PSPath $AppHostPath -Filter $f -Name '.' -Value @{ fileExtension = $ext; allowed = $true } }
    }
    foreach ($p in @(Get-IisPaths)) {
      if ("$(Get-Cfg $c.Filter $c.Name $p.PSPath)" -ne 'False') { Set-Cfg $c.Filter $c.Name $false $p.PSPath }
    }
  }
$check.FixHint = 'Allow the extensions in -AllowedExtensions, then set allowUnlisted=False (can break the site: test it)'
$check
