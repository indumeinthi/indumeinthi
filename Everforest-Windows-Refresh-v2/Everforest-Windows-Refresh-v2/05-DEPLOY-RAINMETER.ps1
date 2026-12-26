<#
  Copies the included Everforest Rainmeter skin and asks Rainmeter to load it.
  Requires Rainmeter to already be installed. No admin rights or downloads.
#>
[CmdletBinding()]
param([int]$X = 80, [int]$Y = 80, [int]$ZPos = -2)

$ErrorActionPreference = 'Stop'
$here = $PSScriptRoot
$palette = Join-Path $here 'Rainmeter\Everforest\@Resources\Palette.inc'
$clock = Join-Path $here 'Rainmeter\Everforest\Clock\Clock.ini'
foreach ($file in @($palette, $clock)) {
  if (-not (Test-Path -LiteralPath $file)) { throw "Required skin file is missing: $file" }
}

$possible = @(
  (Join-Path $env:ProgramFiles 'Rainmeter\Rainmeter.exe'),
  (Join-Path ${env:ProgramFiles(x86)} 'Rainmeter\Rainmeter.exe'),
  (Join-Path $env:LOCALAPPDATA 'Programs\Rainmeter\Rainmeter.exe')
) | Where-Object { $_ -and (Test-Path -LiteralPath $_) }
$rainmeter = $possible | Select-Object -First 1
if (-not $rainmeter) { throw 'Rainmeter.exe was not found in the common install locations. Install/open Rainmeter or load the skin manually.' }

$documents = [Environment]::GetFolderPath('MyDocuments')
$skinsRoot = Join-Path $documents 'Rainmeter\Skins'
$resources = Join-Path $skinsRoot 'Everforest\@Resources'
$skinFolder = Join-Path $skinsRoot 'Everforest\Clock'
New-Item -ItemType Directory -Force -Path $resources, $skinFolder | Out-Null
Copy-Item -LiteralPath $palette -Destination (Join-Path $resources 'Palette.inc') -Force
Copy-Item -LiteralPath $clock -Destination (Join-Path $skinFolder 'Clock.ini') -Force

if (-not (Get-Process -Name Rainmeter -ErrorAction SilentlyContinue)) {
  Start-Process -FilePath $rainmeter
  Start-Sleep -Seconds 4
}

& $rainmeter '!RefreshApp'
Start-Sleep -Seconds 2
& $rainmeter '!ActivateConfig' 'Everforest\Clock' 'Clock.ini'
Start-Sleep -Seconds 1
& $rainmeter '!Move' "$X" "$Y" 'Everforest\Clock'
& $rainmeter '!ZPos' "$ZPos" 'Everforest\Clock'
& $rainmeter '!Draggable' '0' 'Everforest\Clock'
& $rainmeter '!KeepOnScreen' '1' 'Everforest\Clock'
Write-Host "Everforest Rainmeter clock loaded at $X,$Y (ZPos $ZPos)." -ForegroundColor Green
