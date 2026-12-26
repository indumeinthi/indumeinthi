# Everforest Dark Medium (Nthx) for JupyterLab 4

A ground-up JupyterLab theme + configuration that matches your Obsidian theme and Windows Terminal
scheme: muted forest-dark surfaces, warm cream text, soft green/blue/yellow accents, Iosevka Term
Nerd Font for code, and frosted-glass floating surfaces.

Tested on **JupyterLab 4.2.7 and 4.7.0** (headless Chromium, real command-driven screenshots).

## Install (WSL, from your project root — the folder with `pyproject.toml`)

Put `jlab-theme/` next to `pyproject.toml` (your `FontIosevkaTerm.zip` / `FontJetBrainsMono.zip` are
already there). Then:

```zsh
# 1. (optional) build web-font fallbacks from your ZIPs -> jlab-theme/dist/fonts/*.woff2
uv run --with fonttools --with brotli python jlab-theme/nthx.py fonts

# 2. build + install css, fonts, settings defaults, and enable custom CSS
uv run python jlab-theme/nthx.py install

# 3. verify, then restart JupyterLab and hard-refresh the tab (Ctrl+Shift+R)
uv run python jlab-theme/nthx.py doctor
uv run jupyter lab --no-browser
```

You no longer need `--custom-css` or to edit `jupyter_lab_config.py`; `install` writes
`~/.jupyter/jupyter_lab_config.json` with `LabApp.custom_css = true`. Remove everything with
`nthx.py uninstall`. Re-run `install` after editing anything under `css/`.

**Fonts.** Step 1 is only needed if the browser machine lacks the fonts. Every face is declared as
`local("IosevkaTerm NF") -> web-font`, so your Windows-installed Iosevka Term Nerd Font is used
directly (nothing is downloaded). The woff2 files are a fallback for other machines/browsers.

## What is in here

| Path | Purpose |
|---|---|
| `css/00-fonts.css` | `@font-face` for "Nthx Mono" (IosevkaTerm NF) and "Nthx Mono Alt" (JetBrainsMono NF) |
| `css/01-tokens.css` | Palette + **all ~230** `--jp-*` variables mapped to Everforest. Edit colours/fonts/sizes here |
| `css/02-base.css` … `13-rich-output.css` | Base, shell/tabs/status bar, sidebars, notebook, CodeMirror, Markdown, outputs (ANSI, DataFrames, widgets), menus/dialogs/completer/toasts/search/launcher/settings, terminal/console, effects |
| `settings/overrides.json` | Defaults installed as `overrides.d/nthx.json`: JupyterLab Dark base, themed scrollbars, terminal font/size/cursor, line numbers, news popup off |
| `shell/nthx-terminal.sh` | Everforest ANSI palette for the JupyterLab terminal (see below) |
| `ipython/00-nthx-display.py` | Optional IPython startup file: rich table views for numpy arrays, tensors, dicts, Series (`cp` it to `~/.ipython/profile_default/startup/`) |
| `matplotlib/nthx.mplstyle` | Optional plot style: `plt.style.use("…/nthx.mplstyle")` |
| `nthx.py` | `fonts`, `build`, `install`, `uninstall`, `doctor` |
| `tests/` | Screenshot harness used to verify the theme (see "Verifying") |

## Things worth knowing

**Why your old `custom.css` looked half-themed.** JupyterLab appends its theme `<style>` *after*
`custom.css`, and declares the same variables on `:root`; equal specificity + later source = theirs
wins, so none of the old variable overrides applied (only the `!important` rules did). The new
tokens are declared on `body` **and** `:root:root`, and every component rule starts with
`:root body` so it out-specifies JupyterLab's own `.jp-ThemedContainer .x` rules without `!important`
(this also works on 4.0-4.2, which lack that class). The base theme must be **JupyterLab Dark**; the
installer sets it, but if you previously picked a theme in the UI it is saved in
`~/.jupyter/lab/user-settings/` and wins — choose Settings > Theme > JupyterLab Dark once.

**Terminal ANSI colours.** JupyterLab's terminal can only inherit foreground/background/cursor/selection
from the page; its 16 ANSI colours are not settable from CSS or settings. `shell/nthx-terminal.sh`
sets them via xterm.js OSC 4 escape sequences, only inside Jupyter terminals (`$PYXTERM_DIMENSIONS`).
Add to `~/.zshrc`: `source ~/.jupyter/nthx-terminal.sh`

**Transparency.** A web page cannot be transparent to your desktop (that's OS acrylic, as in Windows
Terminal). What is done instead: menus, context menus, the modal command palette, completer,
tooltips, toasts, the find bar and the cell toolbar are translucent `#181825` with backdrop blur; dialogs
dim and blur the page behind them. Turn it off in `css/11-effects.css`.

**CSV/TSV viewer.** It paints on a `<canvas>` with colours hard-coded in JavaScript. `nthx.py build`
appends a generated SVG colour-lookup filter that maps its greys to the palette (Chromium/Firefox;
Safari falls back to JupyterLab's own dark grid).

**Matplotlib images** are bitmaps; use `nthx.mplstyle` for dark plots.

## Customising

* Colours: `css/01-tokens.css` (`--ef-*` palette, then the `--jp-*` mapping).
* UI font: `--nthx-font-ui` (set it to `var(--nthx-font-mono)` for an all-monospace UI).
* Markdown line length: `--nthx-measure` (`none` to use full cell width).
* Code size/line height: `--jp-code-font-size`, `--jp-code-line-height`; terminal font: Settings > Terminal.
* Fonts are split: code cells/editors = Iosevka (`--nthx-font-mono`), outputs = JetBrains Mono (`--nthx-font-output`, `css/12-font-split.css`). Both have ligatures on (`=>`, `!=`).

## Verifying

```zsh
cd jlab-theme/tests && npm install                # once; set CHROME_PATH to use your own Chrome/Edge
./run.sh notebook,menu,settings,terminal2          # screenshots land in tests/out/
```

Scenes are defined in `tests/scenes.mjs`. Run it again after upgrading JupyterLab.

## Troubleshooting

* Page looks unthemed: `nthx.py doctor`; make sure you restarted the server and hard-refreshed. In
  DevTools > Network, `/custom/custom.css` must return 200.
* Half white/half dark: the UI theme is not "JupyterLab Dark" (see above).
* Terminal text mis-spaced right after first load: the web font was still loading; open a new terminal
  or install the font on the OS (the terminal setting lists the installed names first).
