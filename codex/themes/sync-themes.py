#!/usr/bin/env python3.12
"""Apply or export ChatGPT desktop themes. Requires Python 3.11+."""
import argparse
import json
from pathlib import Path
import re
import tempfile
import tomllib

HERE = Path(__file__).resolve().parent
CONFIG = Path.home() / ".codex/config.toml"
PREFIX = "codex-theme-v1:"
MODES = ("light", "dark")


def theme_keys(mode):
    prefix = "appearance" + mode.title()
    return prefix + "CodeThemeId", prefix + "ChromeTheme"


def validate(theme):
    colors = [theme[k] for k in ("accent", "ink", "surface")]
    colors.extend(theme["semanticColors"][k] for k in ("diffAdded", "diffRemoved", "skill"))
    if not all(re.fullmatch(r"#[0-9a-fA-F]{6}", c) for c in colors):
        raise ValueError("Invalid theme color")
    if (type(theme["contrast"]) is not int or not 0 <= theme["contrast"] <= 100
            or type(theme["opaqueWindows"]) is not bool or not isinstance(theme["fonts"], dict)):
        raise ValueError("Invalid theme settings")


def read_exports():
    settings = {}
    for mode in MODES:
        raw = (HERE / f"{mode}.txt").read_text().strip()
        if not raw.startswith(PREFIX):
            raise ValueError(f"Missing {PREFIX} in {mode}.txt")
        data = json.loads(raw[len(PREFIX):])
        code, chrome = theme_keys(mode)
        if data["variant"] != mode or not re.fullmatch(r"[a-z0-9-]+", data["codeThemeId"]):
            raise ValueError(f"Invalid theme in {mode}.txt")
        theme = data["theme"]
        validate(theme)
        # The importer uses null for default fonts. TOML represents them by omission.
        theme["fonts"] = {k: v for k, v in theme["fonts"].items() if v is not None}
        settings[code] = data["codeThemeId"]
        settings[chrome] = theme
    return settings


def render_table(name, values):
    lines = [f"[{name}]\n"]
    for key, value in values.items():
        if not re.fullmatch(r"[\w-]+", key):
            raise ValueError("Unexpected theme key")
        if not isinstance(value, dict):
            lines.append(f"{key} = {json.dumps(value, ensure_ascii=False)}\n")
    for key, value in values.items():
        if isinstance(value, dict):
            lines.append("\n" + render_table(f"{name}.{key}", value))
    return "".join(lines)


def merge(source, settings):
    expected = tomllib.loads(source)
    desktop = expected.setdefault("desktop", {})
    if all(desktop.get(k) == v for k, v in settings.items()):
        return source
    desktop.update(settings)

    # Only edit app-generated tables. Preserve unrelated text, including comments.
    ids = {k: v for k, v in settings.items() if isinstance(v, str)}
    tables = {"desktop." + k: v for k, v in settings.items() if isinstance(v, dict)}
    out = []
    found_desktop = False
    section = ""
    for line in source.splitlines(keepends=True):
        header = re.fullmatch(r"\s*\[(.+?)\]\s*(?:#.*)?", line)
        if header:
            section = header[1].strip()
            if section == "desktop":
                found_desktop = True
                out.append(line.rstrip("\n") + "\n")
                out.extend(f"{k} = {json.dumps(v)}\n" for k, v in ids.items())
                continue
        if any(section == t or section.startswith(t + ".") for t in tables):
            continue
        if section == "desktop" and line.partition("=")[0].strip() in ids:
            continue
        out.append(line)
    if not found_desktop:
        tables = {"desktop": ids, **tables}
    result = "".join(out)
    if result and not result.endswith("\n"):
        result += "\n"
    result += "\n".join(render_table(k, v) for k, v in tables.items())
    if tomllib.loads(result) != expected:
        raise ValueError("Unexpected TOML layout. Config left unchanged.")
    return result


def write(path, original, text):
    if original == text:
        print(f"Already current: {path.name}")
        return
    path.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(dir=path.parent, delete=False) as f:
        tmp = Path(f.name)
    try:
        tmp.write_text(text)
        if path.is_symlink() or (path.read_text() if path.exists() else "") != original:
            raise ValueError(f"{path} is linked or changed during sync. Skipping.")
        tmp.replace(path)
        print(f"Updated {path}")
    finally:
        tmp.unlink(missing_ok=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("command", choices=("apply", "export"))
    args = parser.parse_args()
    source = CONFIG.read_text() if CONFIG.exists() else ""
    if args.command == "apply":
        write(CONFIG, source, merge(source, read_exports()))
        return

    desktop = tomllib.loads(source)["desktop"]
    exports = {}
    for mode in MODES:
        code, chrome = theme_keys(mode)
        theme = desktop[chrome]
        validate(theme)
        theme["fonts"] = {"code": None, "ui": None, **theme["fonts"]}
        data = {"codeThemeId": desktop[code], "theme": theme, "variant": mode}
        exports[HERE / f"{mode}.txt"] = PREFIX + json.dumps(data, separators=(",", ":")) + "\n"
    for path, text in exports.items():
        write(path, path.read_text() if path.exists() else "", text)


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, TypeError, KeyError) as error:
        raise SystemExit(f"Theme sync failed: {error}")
