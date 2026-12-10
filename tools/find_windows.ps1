# PaperAssistant install folders on this PC, one per line, Desktop first (used by the Windows remove script).
# A folder counts only when it holds Uninstall.exe and _internal, and its paths.json carries the program ID
# app.paperassistant (written by the setup). Nothing is changed here. Test: PA_SCAN_ROOTS (folders, ';'-separated).
$ErrorActionPreference = 'SilentlyContinue'
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$id = 'app.paperassistant'
$here = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
if ($env:PA_SCAN_ROOTS) {
  $roots = $env:PA_SCAN_ROOTS -split ';'
} else {
  $roots = @(
    [Environment]::GetFolderPath('Desktop'),
    [Environment]::GetFolderPath('CommonDesktopDirectory'),
    (Join-Path $env:USERPROFILE 'Downloads'),
    [Environment]::GetFolderPath('MyDocuments'),
    (Join-Path $env:LOCALAPPDATA 'Programs'),
    $env:USERPROFILE,
    (Split-Path -Parent $here)
  )
}
$appdata = Join-Path $env:USERPROFILE 'AppData'
$seen = @{}
foreach ($r in $roots) {
  if (-not $r -or -not (Test-Path -LiteralPath $r -PathType Container)) { continue }
  $inApp = $r.StartsWith($appdata, [StringComparison]::OrdinalIgnoreCase)
  Get-ChildItem -LiteralPath $r -Filter 'paths.json' -File -Recurse -Depth 3 | ForEach-Object {
    $d = $_.DirectoryName
    if ($seen.ContainsKey($d)) { return }
    $seen[$d] = $true
    if (-not $inApp -and $d.StartsWith($appdata, [StringComparison]::OrdinalIgnoreCase)) { return }
    if (-not (Test-Path -LiteralPath (Join-Path $d 'Uninstall.exe') -PathType Leaf)) { return }
    if (-not (Test-Path -LiteralPath (Join-Path $d '_internal') -PathType Container)) { return }
    try { $j = Get-Content -LiteralPath $_.FullName -Raw -Encoding UTF8 | ConvertFrom-Json } catch { return }
    if ($j.id -eq $id) { $d }
  }
}
