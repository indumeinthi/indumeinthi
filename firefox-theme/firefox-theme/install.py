#!/usr/bin/env python3
"""
Install / remove the Everforest Dark Medium (Nthx) Firefox theme.

    python install.py                      # auto-detect the default profile
    python install.py --profile "<path>"   # explicit profile folder (about:support > Profile Folder)
    python install.py --list               # show detected profiles
    python install.py --uninstall

Copies chrome/ (userChrome.css, userContent.css, palette, fonts) into <profile>/chrome/ and merges the
prefs from user.js between marker comments (re-running replaces them; your own user.js lines are kept).
Close Firefox first, then start it again. Works for Windows, WSL (Firefox on Windows), Linux, macOS.
"""
from __future__ import annotations
import argparse, configparser, glob, os, re, shutil, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent
BEGIN, END = "// >>> nthx-firefox-theme (managed block)", "// <<< nthx-firefox-theme"
FONT_DIRS = [ROOT.parent / "jlab-theme" / "dist" / "fonts", ROOT / "fonts"]

def firefox_roots() -> list[Path]:
    c: list[Path] = []
    if os.environ.get("APPDATA"):
        c.append(Path(os.environ["APPDATA"]) / "Mozilla" / "Firefox")
    c += [Path(p) / "AppData/Roaming/Mozilla/Firefox" for p in glob.glob("/mnt/c/Users/*")]        # WSL -> Windows Firefox
    c += [Path.home() / ".mozilla/firefox", Path.home() / "snap/firefox/common/.mozilla/firefox",
          Path.home() / ".var/app/org.mozilla.firefox/.mozilla/firefox",
          Path.home() / "Library/Application Support/Firefox"]
    return [p for p in c if (p / "profiles.ini").exists()]

def profiles_in(root: Path) -> list[tuple[Path, bool]]:
    ini = configparser.ConfigParser(); ini.read(root / "profiles.ini", encoding="utf8")
    default_paths = {ini[s].get("Default") for s in ini.sections() if s.startswith("Install") and ini[s].get("Default")}
    out = []
    for s in ini.sections():
        if not s.startswith("Profile") or "Path" not in ini[s]:
            continue
        p = Path(ini[s]["Path"]) if ini[s].get("IsRelative", "1") == "0" else root / ini[s]["Path"]
        is_def = ini[s]["Path"] in default_paths or ini[s].get("Default") == "1"
        if p.exists():
            out.append((p, is_def))
    return out

def pick_profile(explicit: str | None) -> Path:
    if explicit:
        p = Path(explicit).expanduser()
        if not p.exists():
            sys.exit(f"profile folder not found: {p}")
        return p
    found = [(p, d) for r in firefox_roots() for p, d in profiles_in(r)]
    if not found:
        sys.exit("No Firefox profile found. Open about:support in Firefox, copy 'Profile Folder', and pass --profile \"<path>\".")
    defaults = [p for p, d in found if d]
    if len(defaults) == 1 or (len(found) == 1):
        return defaults[0] if defaults else found[0][0]
    print("Several profiles found; pass one with --profile:")
    for p, d in found: print(("  * " if d else "    ") + str(p))
    sys.exit(1)

def strip_block(text: str) -> str:
    return re.sub(rf"\n?{re.escape(BEGIN)}.*?{re.escape(END)}\n?", "\n", text, flags=re.S).strip("\n")

def install(profile: Path) -> None:
    dst = profile / "chrome"; dst.mkdir(exist_ok=True)
    for f in (ROOT / "chrome").glob("*.css"):
        shutil.copy2(f, dst / f.name)
    fonts = next((d for d in FONT_DIRS if d.exists() and list(d.glob("IosevkaTermNF-*.woff2"))), None)
    if fonts:
        (dst / "fonts").mkdir(exist_ok=True)
        for f in fonts.glob("IosevkaTermNF-*.woff2"): shutil.copy2(f, dst / "fonts" / f.name)
        print(f"  fonts    -> {dst/'fonts'} (web-font fallback from {fonts})")
    else:
        print("  fonts    -> none copied; Firefox will use IosevkaTerm Nerd Font if it is installed on the OS")
    uj = profile / "user.js"
    old = strip_block(uj.read_text(encoding="utf8")) if uj.exists() else ""
    block = f"{BEGIN}\n{(ROOT/'user.js').read_text(encoding='utf8').strip()}\n{END}\n"
    uj.write_text((old + "\n\n" if old else "") + block, encoding="utf8")
    print(f"  css      -> {dst}\n  prefs    -> {uj}")

def uninstall(profile: Path) -> None:
    for n in ("userChrome.css", "userContent.css", "nthx-palette.css"):
        (profile / "chrome" / n).unlink(missing_ok=True)
    shutil.rmtree(profile / "chrome" / "fonts", ignore_errors=True)
    uj = profile / "user.js"
    if uj.exists():
        rest = strip_block(uj.read_text(encoding="utf8"))
        uj.write_text(rest + "\n", encoding="utf8") if rest else uj.unlink()
    print(f"removed theme from {profile} (the prefs it set stay in prefs.js until you reset them in about:config)")

def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--profile"); ap.add_argument("--uninstall", action="store_true"); ap.add_argument("--list", action="store_true")
    a = ap.parse_args()
    if a.list:
        for r in firefox_roots():
            for p, d in profiles_in(r): print(("* " if d else "  ") + str(p))
        return
    prof = pick_profile(a.profile)
    print(f"profile: {prof}")
    (uninstall if a.uninstall else install)(prof)
    if not a.uninstall: print("\nClose Firefox completely and start it again. Check about:support > 'Profile Folder' if nothing changes.")

if __name__ == "__main__":
    main()
