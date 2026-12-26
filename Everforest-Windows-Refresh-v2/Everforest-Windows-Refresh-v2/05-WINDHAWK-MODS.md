# Windhawk setup — order, settings and compatibility rules

Windhawk is a runtime mod platform. Its mods can style or change parts of the Windows shell while the relevant processes are running. Review each mod's source and compatibility notes, install one at a time, and disable the last mod if the shell becomes unstable.

## Recommended stack

| Order | Windhawk mod | Starting configuration | Purpose |
|---|---|---|---|
| 1 | Windows 11 Taskbar Styler | Theme: **DockLike**. Then apply `06-TASKBAR-STYLER.yaml` in Textual mode. | Dock shape plus Everforest surfaces and states. |
| 2 | Taskbar height and icon size | Start around **56 px height / 32 px icons**. If it feels oversized, try 52 / 24. | Crisp, proportionate dock. |
| 3 | Taskbar Dock Animation | Max scale **115%** to start; bounce off. Test 110–120%. | Subtle hover lift, not a springy bounce. |
| 4 | Windows 11 Start Menu Styler | Theme: **TranslucentStartMenu**. Apply `07-START-MENU-STYLER.yaml`. | Everforest Start/search surface. |
| 5 | Windows 11 Notification Center Styler | Start with **TranslucentShell**. | Quick Settings and notifications. |
| 6 | Windows 11 Settings Styler | Theme: **Translucent Settings11**. | Settings app surfaces. |
| 7 | Windows 11 File Explorer Styler | Start with **MicaBar**; try **Translucent Explorer11** only if it remains readable. | Explorer tab/command/navigation styling. |
| 8 | Shell Flyout Positions | Centre the Start/quick-settings flyouts only if the layout looks better on your screen. | Consistent flyout alignment. |
| 9 | Slick Window Arrangement | Defaults first. | Smoother snap/arrange movement. |

Official mod pages:

- https://windhawk.net/mods/windows-11-taskbar-styler
- https://windhawk.net/mods/taskbar-icon-size
- https://windhawk.net/mods/taskbar-dock-animation
- https://windhawk.net/mods/windows-11-start-menu-styler
- https://windhawk.net/mods/windows-11-notification-center-styler
- https://windhawk.net/mods/windows-11-settings-styler
- https://windhawk.net/mods/windows-11-file-explorer-styler
- https://windhawk.net/mods/shell-flyout-positions
- https://windhawk.net/mods/slick-window-arrangement

## Why the dock scale is restrained

The Taskbar Dock Animation mod's published notes warn about icon clipping and recommend keeping Max Scale at or below 130% when used with the taskbar sizing mod. Start at 115%; increase only if icons stay fully visible. The first tutorial's 140% example is not the safe starting point.

The Taskbar height and icon size mod notes that the default 24×24 icons can be downscaled from 32px assets. A 32px icon setting is the crisp starting point for the taller dock preset; reduce both height and icon size if it is too large at your display scaling.

## Important compatibility rules

- Do **not** run ExplorerPatcher, StartAllBack, Start11, TranslucentTB, or another taskbar replacement alongside this stack unless you have checked compatibility. They can conflict with Explorer styling.
- The File Explorer Styler uses XAML diagnostics. Its documentation notes that another XAML diagnostics consumer can conflict. Do not stack it with ExplorerBlurMica or another XAML diagnostics tool.
- Keep the original Windows context menu initially. Add **Dark mode context menus** only if classic Win32 menus remain bright. Classic context-menu replacement is optional, not required for the theme.
- Use **Taskbar auto-hide when maximized** only if you prefer the dock to disappear while a window is maximized. Leave it off for the first pass so the dock remains visible while testing.
- The taskbar style cannot recolour every app icon globally. Use custom `.ico` shortcuts for individual apps instead of expecting one toggle to recolour all icons.
- Avoid the OS26/Tahoe bright-liquid-glass asset theme in the taskbar tutorial. Its white app plates and strong glass borders fight the Everforest palette. Borrow its dock geometry and hover motion, not its materials.

## Applying the textual files

For each mod: Home → select the mod → Settings → Textual mode → back up the existing text → paste the matching YAML → Save settings. If there is no visible change, restart Windows Explorer from Task Manager after saving. Restarting Explorer closes/reopens shell windows, so save any open file operations first.

## Safe test sequence

1. Install Taskbar Styler only; confirm the taskbar remains clickable.
2. Add the taskbar height/icon mod; check that the tray and clock are not clipped.
3. Add dock animation; test with 3–4 pinned icons. Keep max scale below 130%.
4. Add Start Menu Styler and verify Start, search and keyboard navigation.
5. Add Notification Center and Settings styling.
6. Add Explorer styling last; disable it immediately if tabs, command bar or navigation becomes unreadable.

If any mod causes a shell problem, disable that mod from Windhawk Home first. Do not keep layering new mods on top of a broken shell.
