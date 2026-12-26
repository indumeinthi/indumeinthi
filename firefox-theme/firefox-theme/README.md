# Everforest Dark Medium (Nthx) for Firefox

Same palette, fonts and design language as the JupyterLab theme (`jlab-theme/`): `#181825` frame,
`#2D353B` content, cream primary buttons, blue accent line on the active tab, Iosevka in the URL bar.
Written and screenshot-tested against **Firefox 162** (new design-token system).

## Install

Put this folder next to `jlab-theme/` (so the Iosevka web fonts can be reused), **close Firefox**, then:

```zsh
cd ~/inb/lab/firefox-theme
python3 install.py            # auto-detects the default profile (Windows Firefox from WSL, Linux, macOS)
# or: python3 install.py --profile "/mnt/c/Users/<you>/AppData/Roaming/Mozilla/Firefox/Profiles/xxxx.default-release"
```

Start Firefox again. If nothing changes: `about:support` > *Profile Folder* is the folder that must contain `chrome/`.
Remove with `python3 install.py --uninstall`.

## What it does

| File | Purpose |
|---|---|
| `chrome/userChrome.css` | Browser UI: tab strip, toolbar, URL bar + dropdown, menus/panels, find bar, sidebar, scrollbars |
| `chrome/userContent.css` | Firefox's own pages (Settings, Add-ons, about:config, new tab) + selection/thin scrollbars on websites |
| `chrome/nthx-palette.css` | The shared `--ef-*` palette and Iosevka `@font-face` (local font first, woff2 fallback) |
| `user.js` | Enables custom stylesheets, dark toolbar/content base, `prefers-color-scheme: dark` for websites, no Mica |
| `tests/shoot.py` | Screenshot harness (Selenium + geckodriver) used to verify it |

## Limits (honest)

* **Websites keep their own colours.** userContent.css only styles Firefox's pages plus selection and scrollbars. To
  dark-theme sites use the Stylus extension.
* **Popup menus** (main menu, context menus) are separate OS windows; I verified their resolved colours/radius
  (`#181825`, cream text, 6px items) but could not capture them as pixels.
* The URL bar pill (e.g. "Not Secure") and a few icons use Firefox's own colours.
* Firefox renames internal variables between releases; if an update breaks something, re-run the harness
  (`python tests/shoot.py . out tabs,urlbar,prefs`) and adjust `userChrome.css`.
* Brave/Chrome cannot do this: Chromium offers no userChrome mechanism.

## Tweaks (userChrome.css)

* Sans URL bar: delete the `font-family` in `#urlbar-input`.  * Tab radius: `--tab-border-radius`.
* Stronger accent: change `--ef-blue` in `nthx-palette.css`.
