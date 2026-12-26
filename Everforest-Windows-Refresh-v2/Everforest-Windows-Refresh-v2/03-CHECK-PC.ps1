<#
  Read-only compatibility report for the Everforest Windows setup.
  - No registry writes, no installs, no downloads, no admin requirement.
  - Does not collect serial numbers, account names, or file contents.
  - Output: PC-compatibility-report.txt beside this script.
#>
[CmdletBinding()]
param([string]$OutputPath = (Join-Path $PSScriptRoot 'PC-compatibility-report.txt'))

$ErrorActionPreference = 'SilentlyContinue'
$lines = New-Object System.Collections.Generic.List[string]
function Add-Line([string]$Text) { [void]$lines.Add($Text) }

$os = Get-CimInstance Win32_OperatingSystem
$cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
$cs = Get-CimInstance Win32_ComputerSystem
$gpus = @(Get-CimInstance Win32_VideoController | Where-Object { $_.Name } | Select-Object Name, DriverVersion, CurrentHorizontalResolution, CurrentVerticalResolution)

Add-Line 'EVERFOREST WINDOWS — LOCAL COMPATIBILITY REPORT'
Add-Line ('Generated: {0}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'))
Add-Line ''
Add-Line '[Windows]'
if ($os) {
  Add-Line ('Edition: {0}' -f $os.Caption)
  Add-Line ('Version: {0}' -f $os.Version)
  Add-Line ('Build: {0}' -f $os.BuildNumber)
  Add-Line ('Architecture: {0}' -f $os.OSArchitecture)
} else { Add-Line 'Could not read Windows version.' }
Add-Line ''
Add-Line '[Hardware]'
if ($cpu) { Add-Line ('CPU: {0}' -f $cpu.Name) }
if ($cs) { Add-Line ('Installed RAM: {0:N1} GB' -f ($cs.TotalPhysicalMemory / 1GB)) }
if ($gpus.Count -gt 0) {
  foreach ($gpu in $gpus) {
    Add-Line ('GPU: {0} | Driver: {1} | Reported mode: {2}x{3}' -f $gpu.Name, $gpu.DriverVersion, $gpu.CurrentHorizontalResolution, $gpu.CurrentVerticalResolution)
  }
} else { Add-Line 'GPU: not detected through Win32_VideoController.' }

Add-Line ''
Add-Line '[Displays]'
try {
  Add-Type -AssemblyName System.Windows.Forms
  foreach ($screen in [System.Windows.Forms.Screen]::AllScreens) {
    Add-Line ('Display: {0}x{1} | Primary: {2}' -f $screen.Bounds.Width, $screen.Bounds.Height, $screen.Primary)
  }
} catch { Add-Line 'Display resolution could not be queried.' }
try {
  $dpi = (Get-ItemProperty 'HKCU:\Control Panel\Desktop' -Name LogPixels -ErrorAction Stop).LogPixels
  if ($dpi) { Add-Line ('LogPixels registry value: {0}' -f $dpi) }
} catch { Add-Line 'Windows display scaling value not available from this registry location.' }

Add-Line ''
Add-Line '[Fonts]'
try {
  Add-Type -AssemblyName System.Drawing
  $fontNames = (New-Object System.Drawing.Text.InstalledFontCollection).Families | ForEach-Object { $_.Name }
  $matches = @($fontNames | Where-Object { $_ -match 'Iosevka|JetBrains' } | Sort-Object -Unique)
  if ($matches.Count) { $matches | ForEach-Object { Add-Line $_ } }
  else { Add-Line 'No Iosevka or JetBrains font family detected.' }
} catch { Add-Line 'Font enumeration unavailable.' }

Add-Line ''
Add-Line '[Running customization apps]'
$names = @('windhawk','rainmeter','Lively','Lively.UI.WinUI','PowerToys','PowerToys.Run','Flow.Launcher')
$found = @(Get-Process -ErrorAction SilentlyContinue | Where-Object { $names -contains $_.ProcessName } | Select-Object -ExpandProperty ProcessName -Unique)
if ($found.Count) { $found | ForEach-Object { Add-Line ('Running: {0}' -f $_) } }
else { Add-Line 'None of the checked customization processes are currently running. (This does not prove they are not installed.)' }

Add-Line ''
Add-Line '[Notes]'
Add-Line 'This report is local and read-only. Review it before sharing; remove any details you do not want to share.'
$lines | Set-Content -LiteralPath $OutputPath -Encoding UTF8
Write-Host "Report written to: $OutputPath" -ForegroundColor Green
Get-Content -LiteralPath $OutputPath
