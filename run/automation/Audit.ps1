<#
  Audit.ps1 - READ-ONLY check of the CIS IIS 10 v1.2.1 items. Changes nothing.
  It loads the small files in .\checks\<part>\ (one file per criterion) and runs them.
  Run from a PowerShell window started as Administrator.

    .\Audit.ps1                        menu: choose what to run
    .\Audit.ps1 -Default               project scope, no menu (for unattended runs)
    .\Audit.ps1 -Level 1               every Level 1 item (-Level 2: every Level 2 item)
    .\Audit.ps1 -All                   every criterion
    .\Audit.ps1 -Part 7                one part (or several: -Part 4,6); add -Level to narrow
    .\Audit.ps1 -Id '1.1','7.4'        named items (always quote ids)
    .\Audit.ps1 -Label before          tag the output folder
    .\Audit.ps1 -BeforeCsv <a> -AfterCsv <b>    only build the before/after report
  Results go to .\out\<time>-...\ (results.csv, results.json, report.html).
#>
[CmdletBinding()]
param(
  [ValidateSet(1, 2, 3, 4, 5, 6, 7)][int[]]$Part,
  [ValidateSet(1, 2)][int[]]$Level,
  [string[]]$Id,
  [Alias('AllL2')][switch]$All,
  [switch]$Default,
  [string]$Label = '',
  [string]$OutDir = (Join-Path $PSScriptRoot 'out'),
  [string]$BeforeCsv,
  [string]$AfterCsv
)
. (Join-Path $PSScriptRoot 'scripts\Common.ps1')

if ($BeforeCsv -or $AfterCsv) {
  Invoke-CisReport -BeforeCsv $BeforeCsv -AfterCsv $AfterCsv -OutDir $OutDir
  return
}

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

$lbl = Get-RunLabel -Mode 'audit' -Part $Part -Label $Label
Invoke-CisRun -Checks $checks -Manual $manual -Mode Audit -Id $Id -AllL2:$All -Level $Level -Label $lbl -OutDir $OutDir -Heading 'CIS IIS 10 - Audit'
