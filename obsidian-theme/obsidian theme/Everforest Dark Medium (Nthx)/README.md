# Everforest Dark Medium (Nthx)

A standalone Obsidian theme built from the **Everforest Dark Medium** Windows Terminal palette supplied by the user. It does not require the Everforest community theme or a remote asset.

## v1.1.1 changes

- Fixed pane and sidebar separator colors by setting Obsidian's dedicated divider variables.
- Increased ribbon icon contrast and disabled the reduced default icon opacity.
- Fixed settings dropdown styling by preserving Obsidian's built-in arrow/background layers and using the supported dropdown variables.

## v1.1.0 changes

- Added a bundled CSS icon set for folders, Markdown notes, code/config files, images, PDFs and Canvas files.
- Added separate closed-folder and open-folder icons.
- Replaced the bright green selected-row outline with a thin warm-neutral outline and subtle background.
- Restyled right-click menus with a translucent `#181825` surface, blur, soft Everforest border and a deep `#11111B` shadow.
- Applied the requested `#11111B` focused and `#181825` unfocused colors to Obsidian's in-app titlebar/chrome surfaces. Obsidian CSS cannot change the native Windows OS window frame itself.

## Palette

| Role | Hex |
|---|---|
| Main background | `#2D353B` |
| Dim background | `#232A2E` |
| Raised background | `#343F44` |
| Border | `#475258` |
| Foreground | `#D3C6AA` |
| Red | `#E67E80` |
| Green | `#A7C080` |
| Yellow | `#DBBC7F` |
| Blue | `#7FBBB3` |
| Purple | `#D699B6` |
| Aqua | `#83C092` |
| Focused frame | `#11111B` |
| Unfocused frame | `#181825` |

## Install

1. Extract this folder into your vault's `.obsidian/themes/` directory.
2. Confirm the folder is named exactly `Everforest Dark Medium (Nthx)`.
3. In Obsidian, open **Settings → Appearance → Themes**.
4. Select **Everforest Dark Medium (Nthx)**.
5. Disable the original Everforest theme and any old CSS snippet previously used to change file-tree indentation or selection styling.

Expected layout:

```text
YourVault/
└── .obsidian/
    └── themes/
        └── Everforest Dark Medium (Nthx)/
            ├── manifest.json
            ├── theme.css
            └── README.md
```

## File explorer icons

The icon set is built into `theme.css` as local SVG masks. It does not require Iconic, Iconize, or an icon font. If another icon plugin also injects file-tree icons, disable that plugin's file-explorer icon display to avoid duplicate icons.

Supported file categories:

- Folders: closed and open states
- Markdown and other files: page icon
- Code/config files: Rust, TypeScript, JavaScript, Python, Go, C/C++, CSS, HTML, JSON, TOML, YAML, shell and Nix
- Images: PNG, JPG/JPEG, GIF, SVG, WebP and AVIF
- PDF documents
- Canvas files

## File explorer layout

The file explorer retains a single controlled indentation mechanism: zero child margin and one child-padding inset per nesting level. Folder labels can shrink and use ellipsis instead of pushing the tree wider.

## Notes

- Dark mode is the supported palette in this release.
- Local SVG masks are embedded in the CSS; the theme does not fetch images or fonts from the network.
- Version: `1.1.1`.
