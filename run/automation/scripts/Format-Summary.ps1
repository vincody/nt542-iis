# Turns the results.csv of one run into a short coloured table (one line per criterion).
# Used by the Ansible playbooks; can also be run by hand:  .\Format-Summary.ps1 -OutDir ..\out\<folder>
param([Parameter(Mandatory = $true)][string]$OutDir, [switch]$NoColor)

$csv = Get-ChildItem -Path $OutDir -Recurse -Filter results.csv | Select-Object -First 1
if (-not $csv) { return 'Khong co ket qua (khong co muc nao de chay).' }
$rows = @(Import-Csv -Path $csv.FullName)

$esc = [char]27
$codes = @{ PASS = '32'; FAIL = '31'; ERROR = '33'; MANUAL = '36'; 'N/A' = '90' }
function Paint([string]$Status) {
  $text = '{0,-7}' -f $Status
  if ($NoColor -or -not $codes[$Status]) { return $text }
  "$esc[$($codes[$Status])m$text$esc[0m"
}
# a criterion has one row per target: the worst status wins
function Get-Worst($Values) {
  foreach ($s in 'ERROR', 'FAIL', 'MANUAL', 'PASS', 'N/A') { if ($Values -contains $s) { return $s } }
}

$items = foreach ($g in ($rows | Group-Object Id)) {
  $before = Get-Worst @($g.Group | ForEach-Object { $_.Before })
  $after = Get-Worst @($g.Group | ForEach-Object { if ($_.After) { $_.After } else { $_.Before } })
  $action = @($g.Group | Where-Object { $_.Action } | ForEach-Object { $_.Action } | Select-Object -First 1)
  [pscustomobject]@{ Id = $g.Name; Title = $g.Group[0].Title; Before = $before; After = $after; Action = "$action" }
}
$items = @($items | Sort-Object { [int]$_.Id.Split('.')[0] }, { [int]$_.Id.Split('.')[1] })
$remediated = @($items | Where-Object { $_.Action }).Count -gt 0

$lines = @()
if ($remediated) { $lines += '{0,-6} {1,-7}    {2,-7} {3}' -f 'ID', 'TRUOC', 'SAU', 'TIEU CHI' }
else { $lines += '{0,-6} {1,-7} {2}' -f 'ID', 'KET QUA', 'TIEU CHI' }
$lines += '-' * 78
foreach ($i in $items) {
  $title = $i.Title -replace '^Ensure ', ''
  if ($title.Length -gt 55) { $title = $title.Substring(0, 52) + '...' }
  if ($remediated) {
    $note = ''
    if ($i.Action -eq 'WhatIf') { $note = '  (se sua)' }
    elseif ($i.Action -like 'FixError*') { $note = "  ($($i.Action))" }
    $lines += '{0,-6} {1} -> {2} {3}{4}' -f $i.Id, (Paint $i.Before), (Paint $i.After), $title, $note
  } else {
    $lines += '{0,-6} {1} {2}' -f $i.Id, (Paint $i.Before), $title
  }
}
$lines += '-' * 78

$count = {
  param($Property)
  (@('PASS', 'FAIL', 'ERROR', 'MANUAL', 'N/A') | ForEach-Object {
      $s = $_
      $n = @($items | Where-Object { $_.$Property -eq $s }).Count
      if ($n) { "$((Paint $s).Replace(' ', '')) $n" }
    }) -join ' | '
}
if ($remediated) {
  $lines += "Truoc: $(& $count 'Before')"
  $lines += "Sau:   $(& $count 'After')"
  if (@($items | Where-Object { $_.Action -eq 'WhatIf' }).Count) { $lines += 'CHI XEM TRUOC: chua sua gi tren may chu.' }
} else {
  $lines += "Tong ($($items.Count) tieu chi): $(& $count 'Before')"
}
$lines -join "`n"
