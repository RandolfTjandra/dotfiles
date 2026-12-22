"""Install the output picker and themes into an existing StableBar config."""
import json
import shutil
from pathlib import Path

source = Path(__file__).resolve().parents[1]
target = Path.home() / ".config/stablebar"
config = (target / "config.json").resolve(strict=True)
original = config.read_text()
data = json.loads(original)
template = json.loads((source / "config.json").read_text())
picker = next(w for w in template["widgets"] if w["id"] == "audio-output")
widgets = data.setdefault("widgets", [])
if not any(w.get("id") == picker["id"] for w in widgets):
    widgets.append(picker)


def insert_picker(order):
    if "sound" in order and picker["id"] not in order:
        order.insert(order.index("sound") + 1, picker["id"])


insert_picker(data.get("widgetOrder", []))
for screen in data.get("screens", {}).values():
    layout = screen.get("layout", {})
    if not any(picker["id"] in group for group in layout.values() if isinstance(group, list)):
        for group in layout.values():
            if isinstance(group, list):
                insert_picker(group)

for name in ("dracula", "vi"):
    destination = target / "packages" / name
    if not destination.exists():
        shutil.copytree(source / "packages" / name, destination)

if data != json.loads(original):
    if config.read_text() != original:
        raise SystemExit("StableBar config changed during installation. Run again.")
    temp = config.with_name("config.json.audio-output.tmp")
    with temp.open("x") as out:
        json.dump(data, out, indent=2, ensure_ascii=False)
        out.write("\n")
    shutil.copymode(config, temp)
    temp.replace(config)
