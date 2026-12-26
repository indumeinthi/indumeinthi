# What can be themed across Windows — and what has limits

| Area | Recommended route | Important limitation |
|---|---|---|
| Desktop | Lively video + matching still wallpaper | Live wallpaper is separate from Windows shell styling. |
| Dock/taskbar | Taskbar Styler + Taskbar height/icon size + Dock Animation | Some taskbar internals change between Windows builds; hover scale can clip icons. |
| Start and Start search | Start Menu Styler | XAML targets/layout may change after Windows updates. |
| Quick Settings / notifications / calendar | Notification Center Styler; Shell Flyout Positions | Some controls may be shared with other ShellExperienceHost surfaces. |
| Windows Settings | Settings Styler | Styles the Settings app, not every application preferences window. |
| File Explorer | File Explorer Styler; start with MicaBar | Explorer's UI is build-sensitive; do not stack multiple XAML diagnostics tools. |
| Context menus | Taskbar/Start styling for WinUI menus; Dark mode context menus for Win32 menus | Different apps can use different menu frameworks; no one mod guarantees every menu. |
| Window snapping | Slick Window Arrangement | Adds motion; test before adding other all-process animation mods. |
| Taskbar clock | Existing Rainmeter widget or Taskbar Clock Customization | Choose one prominent clock treatment; avoid duplicate widgets. |
| System volume/brightness popups | Taskbar Styler targets where supported | Windows updates may change the target names. |
| App icons | Custom `.ico` icons on individual shortcuts | Windhawk does not globally recolour every taskbar app icon. |
| Folder/file type icons | A compatible icon pack or manual per-item changes | Not all system icons can be safely replaced with one global setting. |
| Global UI font | Keep Segoe UI Variable | Registry-wide font replacement is not recommended; use Iosevka in terminal/widget/editor areas. |
| Obsidian, Zed, terminal | Their own themes/config files | These apps are separate from Windows shell styling; their real files are still needed for a full cross-app token audit. |

The most coherent setup is not the one with the most mods. It is the one where each Windows surface uses the same colour roles, radii, transparency and motion rules without multiple tools competing for the same process.
