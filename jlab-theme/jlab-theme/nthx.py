#!/usr/bin/env python3
"""
nthx.py — build / install tool for the Everforest Dark Medium (Nthx) JupyterLab theme.

    uv run --with fonttools --with brotli python jlab-theme/nthx.py fonts      # ZIP -> woff2
    uv run python jlab-theme/nthx.py build                                      # css/*.css -> dist/custom.css
    uv run python jlab-theme/nthx.py install                                    # build + copy + settings + config
    uv run python jlab-theme/nthx.py doctor                                     # verify the installation
    uv run python jlab-theme/nthx.py uninstall

Run through `uv run` from the project so that the *project's* JupyterLab is the one inspected.
"""
from __future__ import annotations

import argparse, json, re, shutil, sys, zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent
CSS_DIR, DIST = ROOT / "css", ROOT / "dist"
FONT_OUT = DIST / "fonts"
VERSION = "2.0.0"

# (zip name patterns, member prefix, output prefix, styles to extract)
STYLES = ["Regular", "Italic", "Bold", "BoldItalic"]
FONT_SETS = [
    (("iosevkaterm",), "IosevkaTermNerdFont", "IosevkaTermNF"),
    (("jetbrainsmono",), "JetBrainsMonoNerdFont", "JetBrainsMonoNF"),
]

# ----------------------------------------------------------------------------- helpers
def say(msg: str = "") -> None:
    try:
        print(msg, flush=True)
    except BrokenPipeError:  # e.g. `| head`
        pass

def jupyter_paths():
    try:
        from jupyter_core.paths import jupyter_config_dir
    except ImportError:
        sys.exit("jupyter_core not importable — run this through `uv run` inside the project.")
    return Path(jupyter_config_dir())

def lab_version() -> str:
    try:
        import jupyterlab
        return jupyterlab.__version__
    except ImportError:
        return "not installed"

def app_settings_dir() -> Path:
    return Path(sys.prefix) / "share" / "jupyter" / "lab" / "settings"

def user_settings_dir() -> Path:
    import os
    env = os.environ.get("JUPYTERLAB_SETTINGS_DIR")
    return Path(env) if env else jupyter_paths() / "lab" / "user-settings"

# ----------------------------------------------------------------------------- fonts
def find_zips(extra: list[str]) -> list[Path]:
    found: list[Path] = [Path(p).expanduser() for p in extra]
    for base in {ROOT, ROOT.parent, Path.cwd()}:
        found += sorted(base.glob("*.zip"))
    seen, out = set(), []
    for z in found:
        if z.exists() and z.resolve() not in seen and re.search(r"iosevka|jetbrains", z.name, re.I):
            seen.add(z.resolve()); out.append(z)
    return out

def cmd_fonts(args) -> int:
    try:
        from fontTools.ttLib import TTFont
        import brotli  # noqa: F401
    except ImportError:
        say("Need fonttools + brotli:  uv run --with fonttools --with brotli python jlab-theme/nthx.py fonts")
        return 1
    zips = find_zips(args.zip)
    if not zips:
        say("No font ZIPs found. Put FontIosevkaTerm.zip / FontJetBrainsMono.zip next to pyproject.toml or pass --zip.")
        return 1
    FONT_OUT.mkdir(parents=True, exist_ok=True)
    tmp = DIST / ".tmp"; tmp.mkdir(exist_ok=True)
    done = 0
    for zpath in zips:
        key = zpath.name.lower()
        spec = next((s for s in FONT_SETS if any(p in key for p in s[0])), None)
        if not spec:
            continue
        _, member_prefix, out_prefix = spec
        with zipfile.ZipFile(zpath) as zf:
            names = {Path(n).name: n for n in zf.namelist()}
            for style in STYLES:
                member = f"{member_prefix}-{style}.ttf"
                out = FONT_OUT / f"{out_prefix}-{style}.woff2"
                if out.exists() and not args.force:
                    say(f"  = {out.name} (exists)"); done += 1; continue
                if member not in names:
                    say(f"  ! {member} not in {zpath.name}"); continue
                say(f"  + {out.name}  <- {zpath.name}:{member}  (woff2 compression takes ~1 min)")
                ttf = tmp / member
                with zf.open(names[member]) as src, open(ttf, "wb") as dst:
                    shutil.copyfileobj(src, dst)
                font = TTFont(ttf); font.flavor = "woff2"; font.save(out)
                ttf.unlink()
                done += 1
    shutil.rmtree(tmp, ignore_errors=True)
    say(f"fonts ready: {done} file(s) in {FONT_OUT}")
    return 0

# ----------------------------------------------------------------------------- generated CSS
# The CSV/TSV viewer paints its grid on a <canvas> with colours hard-coded in JavaScript
# (void #000, rows #111/#212121, header #424242, text #F5F5F5), so CSS variables cannot reach it.
# We recolour the finished pixels with an SVG per-channel lookup table: each grey the grid uses
# is mapped to the matching Everforest surface, and near-white text to the warm cream foreground.
GRID_ANCHORS = [  # (input grey 0-255) -> (r, g, b)
    (0, (35, 42, 46)), (17, (35, 42, 46)), (33, (45, 53, 59)), (66, (61, 72, 77)),
    (120, (110, 120, 118)), (245, (211, 198, 170)), (255, (224, 210, 178)),
]

def datagrid_css() -> str:
    def channel(i: int) -> str:
        vals = []
        for x in range(256):
            for (x0, c0), (x1, c1) in zip(GRID_ANCHORS, GRID_ANCHORS[1:]):
                if x0 <= x <= x1:
                    t = 0 if x1 == x0 else (x - x0) / (x1 - x0)
                    vals.append(f"{(c0[i] + (c1[i] - c0[i]) * t) / 255:.4f}".rstrip("0").rstrip("."))
                    break
        return " ".join(vals)
    svg = ("<svg xmlns='http://www.w3.org/2000/svg'><filter id='f' color-interpolation-filters='sRGB'>"
           "<feComponentTransfer>"
           + "".join(f"<feFunc{n} type='table' tableValues='{channel(i)}'/>" for i, n in enumerate("RGB"))
           + "</feComponentTransfer></filter></svg>")
    uri = "data:image/svg+xml," + svg.replace("<", "%3C").replace(">", "%3E").replace("#", "%23").replace('"', "'")
    return ("/* generated by nthx.py (datagrid_css): recolours the canvas-drawn CSV/TSV grid */\n"
            ":root body.jp-ThemedContainer .jp-CSVViewer-grid, :root body.jp-ThemedContainer .jp-CSVViewer .lm-DataGrid {\n"
            f'  filter: url("{uri}#f");\n}}\n')

# ----------------------------------------------------------------------------- build
def cmd_build(_args=None) -> Path:
    parts = sorted(CSS_DIR.glob("*.css"))
    if not parts:
        sys.exit("no css/*.css found")
    header = (f"/* Everforest Dark Medium (Nthx) for JupyterLab 4 — v{VERSION}\n"
              f" * GENERATED by nthx.py from css/*.css — edit the sources, not this file. */\n")
    body = "\n".join(f"\n/* ═════ {p.name} ═════ */\n" + p.read_text(encoding="utf8") for p in parts)
    body += "\n/* ═════ generated ═════ */\n" + datagrid_css()
    DIST.mkdir(exist_ok=True)
    out = DIST / "custom.css"
    out.write_text(header + body, encoding="utf8")
    say(f"built {out}  ({out.stat().st_size/1024:.1f} KiB from {len(parts)} files)")
    return out

# ----------------------------------------------------------------------------- install
def merge_json(path: Path, data: dict) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(data, indent=2) + "\n", encoding="utf8")

def cmd_install(args) -> int:
    css = cmd_build()
    cfg = jupyter_paths()
    custom = cfg / "custom"
    custom.mkdir(parents=True, exist_ok=True)
    shutil.copy2(css, custom / "custom.css")
    say(f"  css      -> {custom/'custom.css'}")

    if FONT_OUT.exists() and any(FONT_OUT.glob("*.woff2")):
        (custom / "fonts").mkdir(exist_ok=True)
        n = 0
        for f in FONT_OUT.glob("*.woff2"):
            shutil.copy2(f, custom / "fonts" / f.name); n += 1
        say(f"  fonts    -> {custom/'fonts'}  ({n} files)")
    else:
        say("  fonts    -> none built; the theme will use fonts installed on your OS "
            "(run the `fonts` command to also ship web-font fallbacks)")

    # enable custom CSS without hand-editing jupyter_lab_config.py
    # (a plain .json is used on purpose: jupyter_lab_config.d/ is NOT read for LabApp traits)
    conf = cfg / "jupyter_lab_config.json"
    data = json.loads(conf.read_text(encoding="utf8")) if conf.exists() else {}
    data.setdefault("LabApp", {})["custom_css"] = True
    merge_json(conf, data)
    say(f"  config   -> {conf}  (LabApp.custom_css = True)")

    # settings: overrides.d is *defaults*, namespaced, and never clobbers your saved settings
    ov = app_settings_dir() / "overrides.d"
    ov.mkdir(parents=True, exist_ok=True)
    shutil.copy2(ROOT / "settings" / "overrides.json", ov / "nthx.json")
    say(f"  settings -> {ov/'nthx.json'}")

    shutil.copy2(ROOT / "shell" / "nthx-terminal.sh", cfg / "nthx-terminal.sh")
    say(f"  terminal -> {cfg/'nthx-terminal.sh'}  (optional ANSI palette, see README)")

    # warn about saved user settings that would win over the defaults above
    us = user_settings_dir() / "@jupyterlab" / "apputils-extension" / "themes.jupyterlab-settings"
    if us.exists() and re.search(r'"theme"\s*:\s*"(?!JupyterLab Dark")', us.read_text(encoding="utf8")):
        say(f"\n  NOTE: {us} pins another theme. Pick Settings > Theme > JupyterLab Dark once "
            "(the theme is the base layer this stylesheet recolours).")
    say(f"\nInstalled for JupyterLab {lab_version()}. Restart `jupyter lab` and hard-refresh (Ctrl+Shift+R).")
    return 0

def cmd_uninstall(_args) -> int:
    cfg = jupyter_paths()
    conf = cfg / "jupyter_lab_config.json"
    if conf.exists():
        data = json.loads(conf.read_text(encoding="utf8"))
        data.get("LabApp", {}).pop("custom_css", None)
        if not data.get("LabApp"): data.pop("LabApp", None)
        if data: merge_json(conf, data)
        else: conf.unlink()
        say(f"  cleaned {conf}")
    for p in [cfg/"custom"/"custom.css", cfg/"custom"/"fonts",
              app_settings_dir()/"overrides.d"/"nthx.json", cfg/"nthx-terminal.sh"]:
        if p.is_dir(): shutil.rmtree(p); say(f"  removed {p}")
        elif p.exists(): p.unlink(); say(f"  removed {p}")
    return 0

def cmd_doctor(_args) -> int:
    ok = True
    def chk(label, cond, hint=""):
        nonlocal ok
        say(f"  [{'ok' if cond else 'FAIL'}] {label}" + ("" if cond else f"  -> {hint}"))
        ok &= bool(cond)
    cfg = jupyter_paths()
    v = lab_version()
    say(f"JupyterLab {v}   config dir {cfg}")
    chk("JupyterLab >= 4.0", v != "not installed" and int(v.split(".")[0]) >= 4, "this theme targets JupyterLab 4+")
    chk("custom.css installed", (cfg/"custom"/"custom.css").exists(), "run: install")
    chk("custom.css is current", (cfg/"custom"/"custom.css").exists() and (DIST/"custom.css").exists()
        and (cfg/"custom"/"custom.css").read_bytes() == (DIST/"custom.css").read_bytes(), "run: install")
    conf = cfg / "jupyter_lab_config.json"
    chk("custom_css enabled", conf.exists() and json.loads(conf.read_text(encoding="utf8")).get("LabApp", {}).get("custom_css") is True,
        "run: install (or set c.LabApp.custom_css = True)")
    chk("settings overrides installed", (app_settings_dir()/"overrides.d"/"nthx.json").exists(), "run: install")
    fonts = list((cfg/"custom"/"fonts").glob("*.woff2")) if (cfg/"custom"/"fonts").exists() else []
    chk("web-font fallbacks present (optional)", len(fonts) >= 4, "run: fonts, then install — only needed if the fonts are not installed on the OS")
    return 0 if ok else 1

def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)
    f = sub.add_parser("fonts"); f.add_argument("--zip", action="append", default=[]); f.add_argument("--force", action="store_true")
    sub.add_parser("build"); sub.add_parser("install"); sub.add_parser("uninstall"); sub.add_parser("doctor")
    a = ap.parse_args()
    return {"fonts": cmd_fonts, "build": lambda x: (cmd_build(), 0)[1], "install": cmd_install,
            "uninstall": cmd_uninstall, "doctor": cmd_doctor}[a.cmd](a)

if __name__ == "__main__":
    sys.exit(main())
