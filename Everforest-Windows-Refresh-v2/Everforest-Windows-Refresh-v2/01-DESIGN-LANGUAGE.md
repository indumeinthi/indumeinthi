# Design language — Everforest: Desk on the Hill

## 1. The core idea

**Nature outside; a warm technical shelter inside.** The desktop is the open landscape (prospect). Windows, menus, the terminal, Obsidian and Zed are the refuge: dark, matte, warm, carefully spaced and easy to read.

The Pinterest notes already present in the supplied design file describe a recurring mix of huge skies, green/blue landscapes, a small human inside a large scene, technology reclaimed by nature, plants, wood, warm lamps, and cozy workspaces. Those notes are a useful direction, but the original Pinterest collage itself was not attached in this conversation, so this document treats that synthesis as a prior interpretation rather than a fresh image-by-image verification.

## 2. Three layers, not one flat palette

1. **Everforest content surfaces:** `void`, `base`, `raised`, `hover`, and `line`. These belong inside app surfaces and panels.
2. **Cool shell frames:** `frame` and `frameDeep` use the Catppuccin Mantle/Crust colours already present in your pack. They are a deliberate secondary frame layer, not native Everforest colours.
3. **Warm light and restrained state colours:** cream is the main text colour; leaf is the one primary interaction accent; amber means something is active/on. Other accents are semantic only.

## 3. Colour roles

| Token | Hex | Role |
|---|---|---|
| void | `#232A2E` | deepest Everforest content surface |
| base | `#2D353B` | main window and Start surface |
| raised | `#343F44` | cards and raised panels |
| hover | `#3D484D` | hover surface |
| line | `#475258` | quiet dividers and borders |
| frame | `#181825` | taskbar, outer shell and widget frame |
| frameDeep | `#11111B` | deepest frame/shadow |
| fg | `#D3C6AA` | primary warm text |
| muted | `#9DA9A0` | secondary text |
| faint | `#859289` | tertiary text |
| leaf | `#A7C080` | primary focus, selection and progress |
| aqua | `#83C092` | secondary state/data accent |
| sky | `#7FBBB3` | information and links |
| lamp | `#DBBC7F` | active/running/on indicator |
| sunset | `#E69875` | attention state |
| blossom | `#D699B6` | syntax or rare highlight |
| berry | `#E67E80` | error state only |

Wallpaper-derived tones: dusk `#3A4E64`, storm `#3C4956`, valley `#43515C`, grass shade `#1F2820`, meadow `#3E492E`, meadow light `#5F6A55`, cloud light `#DACCB6`, horizon warm `#D0AE90`.

Pinterest-estimated colours in the earlier notes: sage `#789F8B`, olive `#7C7057`, near-black green `#191F1A`, moss `#2F4A3A`. These were estimated by eye in the existing notes, not measured from the source collage.

## 4. Material recipe

- Taskbar/dock: frame tint `#CC181825` (80% alpha), blur around 24–30, very low noise, a subtle cream hairline.
- Start and search: Everforest void/base tint around 90% alpha, blur around 24–30, not a completely transparent pane.
- Context menus: frame tint around 82% alpha, one thin low-contrast border.
- Tooltips: nearly opaque void surface; clarity beats transparency here.
- Widget: frame backing around 69% alpha; whole widget about 78% while idle and 100% on hover.
- Explorer: prefer native Mica or a restrained File Explorer Styler theme first. Avoid stacking multiple blur/XAML tools.

Alpha reminders for XAML `#AARRGGBB`: `FF` = 100%, `F2` = 95%, `EB` = 92%, `E6` = 90%, `D9` = 85%, `D1` = 82%, `CC` = 80%, `B0` = 69%, `40` = 25%, `33` = 20%, `26` = 15%, `1F` = 12%.

## 5. Geometry and typography

- Small controls: 4–6 px radius.
- Dock/taskbar buttons: 9–10 px radius.
- Menus: 10–12 px radius.
- Flyouts: 12–14 px radius.
- Start menu: 16 px radius.
- Desktop widget: 20 px radius.
- Borders: usually 1 px, low contrast; no bright white outlines.
- Windows UI: retain Segoe UI Variable for native readability.
- Technical text, widget numbers and terminal-like labels: IosevkaTerm Nerd Font.
- JetBrains Mono may remain as a secondary coding font where you already use it; do not force it onto every Windows menu.

## 6. Desktop composition

The uploaded moving wallpaper is a 1920×1080 H.264 clip at 30 FPS, approximately 4.67 seconds long. It shows a small person on a grassy ridge, a vast storm sky, bright cloud edges toward the right, and dark meadow along the bottom.

Suggested placement:

- Widget: upper-left, around `(80, 80)` at 1920×1080; keep it within the dark storm area.
- Preserve the person and ridge; do not put desktop text or icons over them.
- Do not put labels over the brightest cloud area on the right.
- Dock: bottom-centre, over the dark grass.
- Desktop icons: optional hide; if you keep icons, use only a few and keep the centre-left subject unobstructed.

The included `wallpaper-still-2sec.png` is a still extracted from the supplied video for the static wallpaper/lock-screen fallback.

## 7. Motion language

**Wind, not machines.** Hover scale should be modest; no constant pulsing or springy bounce.

- Taskbar hover: use dock scale around 110–120%; start at 115%.
- Bounce: off.
- Window arrangement: use a smooth slide/ease-out mod, but keep default timing initially.
- Widget opacity: 400 ms fade.
- Wallpaper: preserve the source's calm movement; do not artificially accelerate it.
- Keep normal Windows animation effects enabled.

## 8. Rules

Do:
- use cool surfaces and warm light;
- reserve leaf for interaction/focus and amber for active/on states;
- use 80–90% opacity for important glass surfaces;
- keep the desktop open and the widget quiet;
- make every panel feel like part of one family.

Avoid:
- mixing a bright white OS26/Tahoe glass treatment into the Everforest palette;
- painting the whole taskbar green;
- pure white/pure black as the dominant UI colours;
- very large dock bounce scales;
- stacking multiple shell-modification tools;
- claiming a menu is themed if that menu belongs to a separate app or framework.
