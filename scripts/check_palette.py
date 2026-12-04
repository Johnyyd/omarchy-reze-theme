#!/usr/bin/env python3
"""Validate Reze palette consistency across generated and hand-maintained files.

Run after `build.sh`. Fails on drift, unreadable muted text, broken ANSI
slots, missing required shell keys, leftover `{{ }}` placeholders, deprecated
colors, or changes to Hyprland rounding/gaps/border ownership.
"""
from __future__ import annotations

import json
import re
import sys
import tomllib
from pathlib import Path

ANSI_ORDER = [f"color{i}" for i in range(16)]
TERMINAL_NAMES = ["black", "red", "green", "yellow", "blue", "magenta", "cyan", "white"]

VSCODE_ANSI = {
    "terminal.ansiBlack": "color0",
    "terminal.ansiRed": "color1",
    "terminal.ansiGreen": "color2",
    "terminal.ansiYellow": "color3",
    "terminal.ansiBlue": "color4",
    "terminal.ansiMagenta": "color5",
    "terminal.ansiCyan": "color6",
    "terminal.ansiWhite": "color7",
    "terminal.ansiBrightBlack": "color8",
    "terminal.ansiBrightRed": "color9",
    "terminal.ansiBrightGreen": "color10",
    "terminal.ansiBrightYellow": "color11",
    "terminal.ansiBrightBlue": "color12",
    "terminal.ansiBrightMagenta": "color13",
    "terminal.ansiBrightCyan": "color14",
    "terminal.ansiBrightWhite": "color15",
}

AETHER_ANSI = {
    "terminal.ansi.black": "color0",
    "terminal.ansi.red": "color1",
    "terminal.ansi.green": "color2",
    "terminal.ansi.yellow": "color3",
    "terminal.ansi.blue": "color4",
    "terminal.ansi.magenta": "color5",
    "terminal.ansi.cyan": "color6",
    "terminal.ansi.white": "color7",
    "terminal.ansi.bright_black": "color8",
    "terminal.ansi.bright_red": "color9",
    "terminal.ansi.bright_green": "color10",
    "terminal.ansi.bright_yellow": "color11",
    "terminal.ansi.bright_blue": "color12",
    "terminal.ansi.bright_magenta": "color13",
    "terminal.ansi.bright_cyan": "color14",
    "terminal.ansi.bright_white": "color15",
}

# Files that should contain both background and foreground as hex colors.
STAMP_FILES = [
    "colors.css",
    "shell.toml",
    "kitty.conf",
    "alacritty.toml",
    "ghostty.conf",
    "foot.ini",
    "cliamp.toml",
    "neovim.lua",
    "helix.toml",
    "obsidian.css",
    "vscode-theme.json",
    "aether.zed.json",
    "pi.json",
    "claude.json",
    "vencord.theme.css",
    "warp.yaml",
    "gtk.css",
    "aether.override.css",
    "walker.css",
    "btop.theme",
]

GENERATED_TERMINAL = ["kitty.conf", "alacritty.toml", "ghostty.conf", "foot.ini", "cliamp.toml"]
DEPRECATED = ["#6C6280"]

FAILURES: list[str] = []


def fail(msg: str) -> None:
    FAILURES.append(msg)


def hexu(h: str) -> str:
    return h.upper()


def contrast(fg: str, bg: str) -> float:
    def lum(h: str) -> float:
        h = h.lstrip("#")
        rgb = [int(h[i : i + 2], 16) / 255.0 for i in (0, 2, 4)]
        lin = [c / 12.92 if c <= 0.03928 else ((c + 0.055) / 1.055) ** 2.4 for c in rgb]
        return 0.2126 * lin[0] + 0.7152 * lin[1] + 0.0722 * lin[2]

    la, lb = lum(fg), lum(bg)
    hi, lo = max(la, lb), min(la, lb)
    return (hi + 0.05) / (lo + 0.05)


def strip_jsonc(text: str) -> str:
    out: list[str] = []
    i = 0
    in_str = False
    esc = False
    n = len(text)
    while i < n:
        c = text[i]
        if in_str:
            out.append(c)
            if esc:
                esc = False
            elif c == "\\":
                esc = True
            elif c == '"':
                in_str = False
            i += 1
            continue
        if c == '"':
            in_str = True
            out.append(c)
            i += 1
            continue
        if c == "/" and i + 1 < n and text[i + 1] == "/":
            j = text.find("\n", i)
            if j < 0:
                break
            i = j
            continue
        if c == "/" and i + 1 < n and text[i + 1] == "*":
            j = text.find("*/", i + 2)
            if j < 0:
                break
            i = j + 2
            continue
        out.append(c)
        i += 1
    return re.sub(r",\s*([}\]])", r"\1", "".join(out))


def load_toml(path: Path) -> dict:
    return tomllib.loads(path.read_text())


def main() -> int:
    repo = Path(sys.argv[1] if len(sys.argv) > 1 else ".").resolve()
    colors_path = repo / "colors.toml"
    if not colors_path.is_file():
        print(f"❌ colors.toml not found at {colors_path}", file=sys.stderr)
        return 1

    palette = load_toml(colors_path)
    flat: dict[str, str] = {}
    for k, v in palette.items():
        if isinstance(v, str) and re.fullmatch(r"#[0-9A-Fa-f]{6}", v):
            flat[k] = hexu(v)

    bg = flat.get("background", "")
    fg = flat.get("foreground", "")
    muted = flat.get("muted", "")
    accent = flat.get("accent", "")
    if not bg or not fg:
        fail("colors.toml missing background/foreground")

    # ANSI slots must exist.
    for key in ANSI_ORDER:
        if key not in flat:
            fail(f"colors.toml missing ANSI {key}")
    for key in ["muted", "dark_fg", "color8", "lighter_bg"]:
        if key not in flat:
            fail(f"colors.toml missing {key}")

    # Readable low-emphasis text.
    if muted and bg:
        ratio = contrast(muted, bg)
        if ratio < 4.5:
            fail(f"muted {muted} contrast {ratio:.2f}:1 on {bg} < 4.5:1")
    for key in ["dark_fg", "color8"]:
        c = flat.get(key)
        if c and bg:
            ratio = contrast(c, bg)
            if ratio < 4.5:
                fail(f"{key} {c} contrast {ratio:.2f}:1 on {bg} < 4.5:1")
    if fg and bg:
        if contrast(fg, bg) < 4.5:
            fail(f"foreground contrast {contrast(fg, bg):.2f}:1 < 4.5:1")
    if accent and bg:
        if contrast(accent, bg) < 3.0:
            fail(f"accent contrast {contrast(accent, bg):.2f}:1 < 3.0:1")

    # shell.toml required keys + polkit accent readability.
    shell = load_toml(repo / "shell.toml")
    bar = shell.get("bar", {})
    for key in ["active", "size-horizontal", "size-vertical", "background", "text"]:
        if key not in bar:
            fail(f"shell.toml [bar] missing {key}")
    polkit = shell.get("polkit", {})
    pa = polkit.get("accent", "")
    pbg = polkit.get("background", bg)
    if pa and pbg:
        ratio = contrast(pa, pbg)
        if ratio < 3.0:
            fail(f"shell.toml [polkit] accent {pa} contrast {ratio:.2f}:1 on {pbg} < 3.0:1")
    if not polkit.get("accent"):
        fail("shell.toml [polkit] missing accent")

    # Hyprland: theme owns rounding=12, not gaps/border size.
    hypr = (repo / "hyprland.lua").read_text()
    if not re.search(r"rounding\s*=\s*12\b", hypr):
        fail("hyprland.lua missing decoration rounding = 12")
    for forbidden in ["gaps_in", "gaps_out", "border_size"]:
        if forbidden in hypr:
            fail(f"hyprland.lua must not set {forbidden}")
    for token in ["rgba(8B84B8ff)", "rgba(855E8Dee)", "rgba(94BA81cc)"]:
        if token not in hypr:
            fail(f"hyprland.lua missing active border token {token}")

    # background/foreground stamp on key files.
    for name in STAMP_FILES:
        p = repo / name
        if not p.is_file():
            fail(f"missing {name}")
            continue
        s = p.read_text()
        if bg and bg not in s.upper() and bg.lstrip("#") not in s.upper():
            fail(f"{name} missing background {bg}")
        if fg and fg not in s.upper() and fg.lstrip("#") not in s.upper():
            fail(f"{name} missing foreground {fg}")

    # no leftover template placeholders in generated terminals.
    for name in GENERATED_TERMINAL:
        p = repo / name
        if p.is_file() and "{{" in p.read_text():
            fail(f"{name} contains unreplaced '{{{{ ... }}}}' placeholder")

    # deprecated colors outside docs.
    skip_dirs = {".git", "backgrounds"}
    for p in repo.rglob("*"):
        if not p.is_file():
            continue
        if any(part in skip_dirs for part in p.parts):
            continue
        if p.suffix.lower() in {".md", ".png", ".jpg", ".mp4", ".webp"}:
            continue
        if p.name in {"check_palette.py"}:
            continue
        try:
            s = p.read_text()
        except UnicodeDecodeError:
            continue
        for dep in DEPRECATED:
            if dep.upper() in s.upper():
                fail(f"{p.relative_to(repo)} still contains deprecated {dep}")

    # ANSI consistency.
    if "color6" in flat and "cyan" in flat and flat["color6"] != flat["cyan"]:
        fail(f"color6 {flat['color6']} != cyan {flat['cyan']}")
    if "color14" in flat and "bright_cyan" in flat and flat["color14"] != flat["bright_cyan"].upper():
        fail(f"color14 {flat['color14']} != bright_cyan {flat['bright_cyan']}")

    # kitty.conf
    kitty = (repo / "kitty.conf").read_text()
    for i, key in enumerate(ANSI_ORDER):
        want = flat.get(key)
        if not want:
            continue
        if not re.search(rf"\bcolor{i}\s+{re.escape(want)}\b", kitty, re.I):
            fail(f"kitty.conf color{i} != {want}")

    # ghostty.conf
    ghostty = (repo / "ghostty.conf").read_text()
    for i, key in enumerate(ANSI_ORDER):
        want = flat.get(key)
        if not want:
            continue
        if not re.search(rf"\bpalette\s*=\s*{i}={re.escape(want)}\b", ghostty, re.I):
            fail(f"ghostty.conf palette {i} != {want}")

    # foot.ini
    foot = (repo / "foot.ini").read_text()
    for i in range(8):
        normal = flat.get(f"color{i}")
        bright = flat.get(f"color{i + 8}")
        if normal and not re.search(rf"\bregular{i}={re.escape(normal.lstrip('#'))}\b", foot, re.I):
            fail(f"foot.ini regular{i} != {normal}")
        if bright and not re.search(rf"\bbright{i}={re.escape(bright.lstrip('#'))}\b", foot, re.I):
            fail(f"foot.ini bright{i} != {bright}")

    # alacritty.toml
    ala = load_toml(repo / "alacritty.toml")
    acolors = ala.get("colors", {})
    for group, base in (("normal", 0), ("bright", 8)):
        section = acolors.get(group, {})
        for i, name in enumerate(TERMINAL_NAMES):
            want = flat.get(f"color{base + i}")
            got = section.get(name)
            if want and isinstance(got, str) and hexu(got) != want:
                fail(f"alacritty {group}.{name} != {want} (got {got})")

    # VS Code terminal ansi
    vscode = json.loads((repo / "vscode-theme.json").read_text())
    vcolors = vscode.get("colors", {})
    for key, slot in VSCODE_ANSI.items():
        want = flat.get(slot)
        got = vcolors.get(key)
        if want and isinstance(got, str) and hexu(got) != want:
            fail(f"vscode {key} != {want} (got {got})")

    # Zed
    aether = json.loads((repo / "aether.zed.json").read_text())
    astyle = aether["themes"][0]["style"]
    for key, slot in AETHER_ANSI.items():
        want = flat.get(slot)
        got = astyle.get(key)
        if want and isinstance(got, str) and hexu(got) != want:
            fail(f"zed {key} != {want} (got {got})")

    # Pi
    pi = json.loads((repo / "pi.json").read_text())
    pvars = pi.get("vars", {})
    for key in ANSI_ORDER:
        want = flat.get(key)
        got = pvars.get(key)
        if want and isinstance(got, str) and hexu(got) != want:
            fail(f"pi {key} != {want} (got {got})")
    if pvars.get("mutedText", "").upper() != muted:
        fail(f"pi mutedText != {muted}")
    if pvars.get("dimText", "").upper() != muted:
        fail(f"pi dimText != {muted}")

    # Vencord ANSI CSS vars
    vencord = (repo / "vencord.theme.css").read_text()
    for i, key in enumerate(ANSI_ORDER):
        want = flat.get(key)
        if not want:
            continue
        if not re.search(rf"--color{i:02d}:\s*{re.escape(want)};", vencord, re.I):
            fail(f"vencord --color{i:02d} != {want}")

    # colors.css
    css = (repo / "colors.css").read_text()
    for key in ANSI_ORDER + ["background", "foreground", "accent"]:
        if key in flat and not re.search(rf"@define-color\s+{re.escape(key)}\s+{re.escape(flat[key])}\b", css, re.I):
            fail(f"colors.css @define-color {key} != {flat[key]}")

    # Structured parse: JSON / JSONC / TOML / YAML.
    for p in [
        "vscode-theme.json", "aether.zed.json", "pi.json", "claude.json",
        "fastfetch.jsonc", "waybar.jsonc", ".omarchy-theme.yml",
    ]:
        path = repo / p
        if not path.is_file():
            continue
        try:
            raw = path.read_text()
            if p.endswith(".json"):
                json.loads(raw)
            elif p.endswith(".jsonc"):
                json.loads(strip_jsonc(raw))
        except Exception as e:  # noqa: BLE001
            fail(f"{p} does not parse: {e}")

    try:
        import yaml  # type: ignore

        for p in ["warp.yaml", ".omarchy-theme.yml"]:
            path = repo / p
            if path.is_file():
                try:
                    yaml.safe_load(path.read_text())
                except Exception as e:  # noqa: BLE001
                    fail(f"{p} does not parse as YAML: {e}")
    except ImportError:
        print("⚠️  PyYAML not installed; skipping YAML parse checks", file=sys.stderr)

    for p in ["colors.toml", "shell.toml", "helix.toml", "alacritty.toml", "cliamp.toml"]:
        path = repo / p
        if not path.is_file():
            continue
        try:
            tomllib.loads(path.read_text())
        except Exception as e:  # noqa: BLE001
            fail(f"{p} does not parse as TOML: {e}")

    if FAILURES:
        print("❌ palette check failed:", file=sys.stderr)
        for msg in FAILURES:
            print(f"  - {msg}", file=sys.stderr)
        return 1

    print(f"✅ palette ok: background={bg} foreground={fg} muted={muted} accent={accent}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
