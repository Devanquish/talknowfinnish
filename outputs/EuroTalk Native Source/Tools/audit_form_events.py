#!/usr/bin/env python3
"""Report visible click handlers that are not represented in native sources."""
import json
from pathlib import Path

root = Path(__file__).resolve().parents[1]
forms = json.loads((root / "Resources/forms.json").read_text())
sources = "\n".join(p.read_text(errors="ignore") for p in (root / "Sources").glob("*.swift"))
events = []

def walk(form, node):
    props = node.get("properties", {})
    event = props.get("OnClick")
    if isinstance(event, str) and event.endswith("Click"):
        events.append((form, node.get("name", ""), bool(props.get("Visible", True)), event))
    for child in node.get("children", []):
        walk(form, child)

for form, tree in forms.items():
    walk(form, tree)

platform = {"TDeleteDlg", "TLoginDialog", "TPasswordDialog", "TNetManControlWindow"}
visible = [(form, name, event) for form, name, is_visible, event in events
           if is_visible and form not in platform
           and event.split("_", 1)[-1] not in sources
           and event not in sources]
print(f"click_events={len(events)}")
print(f"visible_unreferenced={len(visible)}")
for form, name, event in sorted(visible):
    print(f"{form}: {name}: {event}")
raise SystemExit(1 if visible else 0)
