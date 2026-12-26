# Rainmeter desktop widget

The widget uses the quiet upper-left region of the supplied landscape. Its default position is `(80, 80)` on a 1920×1080 display. It shows a greeting, large 24-hour clock, date, CPU and RAM usage.

## Deploy

1. Install Rainmeter if it is not already installed.
2. Copy `Rainmeter/Everforest/@Resources/Palette.inc` to your Rainmeter skin resources directory.
3. Copy `Rainmeter/Everforest/Clock/Clock.ini` to the skin's `Clock` folder.
4. In Rainmeter, refresh all and load `Everforest\Clock\Clock.ini`.
5. Keep the skin near `(80,80)`. If it appears behind the moving wallpaper, use Rainmeter's normal Z-position as a troubleshooting step.

The included `05-DEPLOY-RAINMETER.ps1` automates the copy/load step. It does not install Rainmeter. Run it from this folder in ordinary PowerShell:

```powershell
.\05-DEPLOY-RAINMETER.ps1
```

The deployment script expects `Rainmeter.exe` in one of the common install locations. If Rainmeter was installed somewhere else, use Rainmeter's own skin manager to load the `.ini` manually.

## Tuning

- Change `FontMono` in `Palette.inc` only if the family name shown in Windows does not match `IosevkaTerm Nerd Font`.
- Change `X`/`Y` in the script or move the skin in Rainmeter if your display resolution/scaling is different.
- The widget uses a 400 ms transparency change on hover. Keep the opacity subtle; the wallpaper should remain the main subject.
