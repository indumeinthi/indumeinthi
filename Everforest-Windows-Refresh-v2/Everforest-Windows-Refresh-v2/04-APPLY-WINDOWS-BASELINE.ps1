<#
  Everforest Windows baseline — current-user settings only.

  IMPORTANT:
    - Nothing is changed unless -Apply is supplied.
    - The first run saves a per-value snapshot in:
        %USERPROFILE%\Everforest-Windows-v2-Backup\registry-snapshot.json
    - Later applies do not overwrite that original snapshot.
    - Use -Restore to put the saved values back.
    - Run in ordinary PowerShell; administrator rights are not needed.
#>
[CmdletBinding(DefaultParameterSetName='Apply')]
param(
  [Parameter(ParameterSetName='Apply', Mandatory=$true)][switch]$Apply,
  [Parameter(ParameterSetName='Restore', Mandatory=$true)][switch]$Restore,
  [Parameter(ParameterSetName='Apply')][switch]$MinimalTaskbar,
  [Parameter(ParameterSetName='Apply')][switch]$HideDesktopIcons,
  [Parameter(ParameterSetName='Apply')][switch]$ShowHiddenFiles,
  [Parameter(ParameterSetName='Apply')][switch]$RestartExplorer
)

$ErrorActionPreference = 'Stop'
$BackupDir = Join-Path $env:USERPROFILE 'Everforest-Windows-v2-Backup'
$Snapshot = Join-Path $BackupDir 'registry-snapshot.json'

# Values potentially touched by this script. All are user-scoped DWORDs.
$Targets = @(
  @{ Path='Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'; Name='AppsUseLightTheme' },
  @{ Path='Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'; Name='SystemUsesLightTheme' },
  @{ Path='Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'; Name='EnableTransparency' },
  @{ Path='Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'; Name='ColorPrevalence' },
  @{ Path='Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='TaskbarAl' },
  @{ Path='Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='TaskbarAnimations' },
  @{ Path='Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='HideFileExt' },
  @{ Path='Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='LaunchTo' },
  @{ Path='Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='ShowTaskViewButton' },
  @{ Path='Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='TaskbarDa' },
  @{ Path='Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='TaskbarMn' },
  @{ Path='Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='HideIcons' },
  @{ Path='Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='Hidden' },
  @{ Path='Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='Start_IrisRecommendations' },
  @{ Path='Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced'; Name='Start_TrackDocs' },
  @{ Path='Software\Microsoft\Windows\CurrentVersion\Search'; Name='SearchboxTaskbarMode' }
)

function Get-ValueSnapshot {
  param([string]$Path, [string]$Name)
  $key = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey($Path, $false)
  if (-not $key) {
    return [pscustomobject]@{ Path=$Path; Name=$Name; Exists=$false; Kind='DWord'; Value=$null }
  }
  try {
    if ($key.GetValueNames() -contains $Name) {
      $kind = $key.GetValueKind($Name).ToString()
      $value = $key.GetValue($Name, $null, [Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames)
      return [pscustomobject]@{ Path=$Path; Name=$Name; Exists=$true; Kind=$kind; Value=$value }
    }
    return [pscustomobject]@{ Path=$Path; Name=$Name; Exists=$false; Kind='DWord'; Value=$null }
  } finally { $key.Dispose() }
}

function Set-UserDword {
  param([string]$Path, [string]$Name, [int]$Value)
  $key = [Microsoft.Win32.Registry]::CurrentUser.CreateSubKey($Path)
  try { $key.SetValue($Name, $Value, [Microsoft.Win32.RegistryValueKind]::DWord) }
  finally { $key.Dispose() }
  Write-Host ("  set {0} = {1}" -f $Name, $Value) -ForegroundColor Green
}

function Restart-ExplorerShell {
  Write-Host 'Restarting Explorer. Save open file operations and Explorer windows first.' -ForegroundColor Yellow
  Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue
  Start-Sleep -Seconds 2
  if (-not (Get-Process explorer -ErrorAction SilentlyContinue)) { Start-Process explorer.exe }
}

if ($Restore) {
  if (-not (Test-Path -LiteralPath $Snapshot)) {
    throw "No backup snapshot found at $Snapshot. Nothing was restored."
  }
  $items = @(Get-Content -LiteralPath $Snapshot -Raw | ConvertFrom-Json)
  foreach ($item in $items) {
    $key = [Microsoft.Win32.Registry]::CurrentUser.CreateSubKey([string]$item.Path)
    try {
      if ($item.Exists) {
        $kind = [Microsoft.Win32.RegistryValueKind]([Enum]::Parse([Microsoft.Win32.RegistryValueKind], [string]$item.Kind))
        $value = $item.Value
        if ($kind -eq [Microsoft.Win32.RegistryValueKind]::Binary) { $value = [byte[]]@($item.Value) }
        $key.SetValue([string]$item.Name, $value, $kind)
        Write-Host ("  restored {0}" -f $item.Name) -ForegroundColor Green
      } else {
        $key.DeleteValue([string]$item.Name, $false)
        Write-Host ("  removed newly-created value {0}" -f $item.Name) -ForegroundColor DarkGray
      }
    } finally { $key.Dispose() }
  }
  if ($RestartExplorer) { Restart-ExplorerShell }
  Write-Host 'Restore complete. The backup snapshot was kept.' -ForegroundColor Green
  exit 0
}

if (-not (Test-Path -LiteralPath $BackupDir)) { New-Item -ItemType Directory -Path $BackupDir -Force | Out-Null }
if (-not (Test-Path -LiteralPath $Snapshot)) {
  $saved = foreach ($target in $Targets) { Get-ValueSnapshot -Path $target.Path -Name $target.Name }
  $saved | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $Snapshot -Encoding UTF8
  Write-Host "Original registry values saved to $Snapshot" -ForegroundColor Cyan
} else {
  Write-Host "Using existing original-state snapshot: $Snapshot" -ForegroundColor DarkGray
}

Write-Host '[1/4] Dark mode and transparency' -ForegroundColor Cyan
Set-UserDword 'Software\Microsoft\Windows\CurrentVersion\Themes\Personalize' 'AppsUseLightTheme' 0
Set-UserDword 'Software\Microsoft\Windows\CurrentVersion\Themes\Personalize' 'SystemUsesLightTheme' 0
Set-UserDword 'Software\Microsoft\Windows\CurrentVersion\Themes\Personalize' 'EnableTransparency' 1
Set-UserDword 'Software\Microsoft\Windows\CurrentVersion\Themes\Personalize' 'ColorPrevalence' 0

Write-Host '[2/4] Taskbar baseline' -ForegroundColor Cyan
Set-UserDword 'Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'TaskbarAl' 1
Set-UserDword 'Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'TaskbarAnimations' 1
Set-UserDword 'Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'HideFileExt' 0
Set-UserDword 'Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'LaunchTo' 1
Set-UserDword 'Software\Microsoft\Windows\CurrentVersion\Search' 'SearchboxTaskbarMode' 1

Write-Host '[3/4] Start menu recommendations' -ForegroundColor Cyan
Set-UserDword 'Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'Start_IrisRecommendations' 0
Set-UserDword 'Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'Start_TrackDocs' 0

if ($MinimalTaskbar) {
  Write-Host 'Applying optional minimal-taskbar flags.' -ForegroundColor Cyan
  Set-UserDword 'Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'ShowTaskViewButton' 0
  Set-UserDword 'Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'TaskbarDa' 0
  Set-UserDword 'Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'TaskbarMn' 0
}
if ($HideDesktopIcons) {
  Set-UserDword 'Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'HideIcons' 1
}
if ($ShowHiddenFiles) {
  Set-UserDword 'Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced' 'Hidden' 1
}

Write-Host '[4/4] Done' -ForegroundColor Cyan
Write-Host 'Accent colour is intentionally left for Settings: Personalization > Colors > Custom colour > #A7C080.' -ForegroundColor DarkGray
Write-Host 'Some taskbar registry flags may be ignored by newer Windows builds; use the Settings UI if a control does not change.' -ForegroundColor Yellow
if ($RestartExplorer) { Restart-ExplorerShell }
else { Write-Host 'Restart Explorer manually from Task Manager only if a change has not appeared. Save open work first.' -ForegroundColor DarkGray }
Write-Host 'To undo: .\04-APPLY-WINDOWS-BASELINE.ps1 -Restore' -ForegroundColor Green
