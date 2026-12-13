<#
  Remediate.ps1 - fixes the FAIL items, then re-checks them. CHANGES THE SERVER: use it in the lab VM only.
  It loads the small files in .\checks\<part>\ (one file per criterion) and runs them.
  Backs up the IIS configuration and SCHANNEL registry first.
  Waves: 1 = low risk, 2 = medium, 3 = high (always asks y/N unless -ForceHighRisk).
  Default is all waves; waves 1-2 ask y/N per item unless you add -Force.
  Run from a PowerShell window started as Administrator.

    .\Remediate.ps1                        menu: choose what to run
    .\Remediate.ps1 -Default               project scope, no menu (for unattended runs)
    .\Remediate.ps1 -Level 1               every Level 1 item (-Level 2: every Level 2 item)
    .\Remediate.ps1 -All                   every criterion
    .\Remediate.ps1 -Part 7                one part (or several: -Part 4,6); add -Level to narrow
    .\Remediate.ps1 -Id '1.1','7.4'        named items (always quote ids)
    add -WhatIf to preview, -Wave 1 to limit by risk

  Item 1.2: -HostMap @{ 'SiteA' = 'a.lab.local' }, otherwise <site>.<HostSuffix> is used.
  Item 4.7: only the extensions in -AllowedExtensions stay allowed; edit the list for your site.
  Keep '.' in the list: it allows URLs without an extension, such as / .
  Item 5.1: -LogDir must NOT be on the system drive.
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
  [ValidateSet(1, 2, 3, 4, 5, 6, 7)][int[]]$Part,
  [ValidateSet(1, 2, 3)][int[]]$Wave = @(1, 2, 3),
  [ValidateSet(1, 2)][int[]]$Level,
  [string[]]$Id,
  [Alias('AllL2')][switch]$All,
  [switch]$Default,
  [switch]$Force,
  [switch]$ForceHighRisk,
  [string]$Label = '',
  [string]$OutDir = (Join-Path $PSScriptRoot 'out'),
  [hashtable]$HostMap = @{},
  [string]$HostSuffix = 'lab.local',
  [string]$LogDir = 'D:\IISLogs',
  [string[]]$AllowedExtensions = @('.', '.html', '.htm', '.css', '.js', '.png', '.jpg', '.jpeg', '.gif', '.ico', '.svg', '.txt', '.woff', '.woff2', '.aspx', '.asp')
)
. (Join-Path $PSScriptRoot 'scripts\Common.ps1')

if (-not ($Part -or $Level -or $Id -or $All -or $Default)) {
  $sel = Read-RunSelection
  if ($sel.Part) { $Part = $sel.Part }
  if ($sel.Level) { $Level = $sel.Level }
  if ($sel.Id) { $Id = $sel.Id }
  if ($sel.All) { $All = $true }
}

$checks = @()
$manual = @()
# dot-source here (not inside a function) so variables defined by a check file stay visible
foreach ($file in @(Get-CheckFiles -Root (Join-Path $PSScriptRoot 'checks') -Part $Part)) {
  $def = . $file.FullName
  if ($def.Manual) { $manual += $def } else { $checks += $def }
}

$lbl = Get-RunLabel -Mode 'remediate' -Part $Part -Label $Label
Invoke-CisRun -Checks $checks -Manual $manual -Mode Remediate -Wave $Wave -Id $Id -AllL2:$All -Level $Level -Force:$Force -ForceHighRisk:$ForceHighRisk -Label $lbl -OutDir $OutDir -Heading 'CIS IIS 10 - Remediate'
