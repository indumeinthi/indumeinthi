# Everforest Windows — Desk on the Hill (v2)

A cautious Windows 11 customization pack built around your existing Everforest palette, the uploaded storm-over-meadow video, the Windhawk examples, and the two tutorial transcripts.

## Before changing anything

1. Keep your current setup folder intact. Extract this v2 pack to a **new** folder first.
2. Open `10-SOURCE-AUDIT.md` and `11-MISSING-SOURCES.md` so you know what was reviewed and what still needs to be supplied.
3. Run `03-CHECK-PC.ps1` in ordinary PowerShell. It is read-only and writes a local compatibility report. It does not send anything anywhere.
4. Read `04-APPLY-WINDOWS-BASELINE.ps1`. It changes only current-user (`HKCU`) settings, requires an explicit `-Apply`, and creates a value-by-value restore snapshot before applying changes.
5. Set up Windhawk one mod at a time using `05-WINDHAWK-MODS.md`. Do not install every optional mod at once.
6. Use **Lively** for the video wallpaper. Follow `09-LIVE-WALLPAPER.md`.
7. Deploy the Rainmeter clock only after the wallpaper is positioned. See `Rainmeter/` and `08-DESKTOP-WIDGET.md`.

## Suggested first pass

```powershell
# From this folder, in ordinary Windows PowerShell (not WSL):
.\03-CHECK-PC.ps1

# Apply the low-risk baseline only after reading the script:
.\04-APPLY-WINDOWS-BASELINE.ps1 -Apply -MinimalTaskbar
```

Optional choices:

```powershell
# Also hide desktop icons:
.\04-APPLY-WINDOWS-BASELINE.ps1 -Apply -MinimalTaskbar -HideDesktopIcons

# Also show hidden files:
.\04-APPLY-WINDOWS-BASELINE.ps1 -Apply -MinimalTaskbar -ShowHiddenFiles

# Restore the saved values:
.\04-APPLY-WINDOWS-BASELINE.ps1 -Restore
```

The first snapshot is intentionally kept and is not overwritten by later runs. To take a new original-state snapshot, move or rename `%USERPROFILE%\Everforest-Windows-v2-Backup` before applying again.

## What this pack does not do

- It does not install apps, download themes, or change Windows system files.
- It does not run the supplied Windhawk C++ wallpaper mod.
- It does not apply a global replacement font or replace every Windows icon.
- It does not assume your exact Windows build, display scaling, GPU, or monitor count.
- It does not claim that custom XAML styles have been tested on your PC. Windows updates can change the elements that Windhawk styles target.

## Design goal

A calm, landscape-first desktop with a compact floating dock, cool charcoal/blue-grey shell surfaces, warm cream text, leaf-green interaction states, amber active indicators, soft borders, and slow unobtrusive motion. It should feel like an Everforest Linux desktop translated into Windows, not like a bright macOS glass clone.
