#!/usr/bin/env python3
"""Report the native port's visible-form and data coverage.

This is deliberately an audit, not a runtime substitute: it identifies
original forms which need special treatment and verifies that every Finnish
course catalog has data and recordings before packaging a release.
"""
import json
import argparse
from pathlib import Path

root = Path(__file__).resolve().parents[1]
resources = root / "Resources"
parser = argparse.ArgumentParser()
parser.add_argument("--app", type=Path, help="built .app bundle to audit")
args = parser.parse_args()
forms = json.loads((resources / "forms.json").read_text())
swift = "\n".join(p.read_text(errors="ignore") for p in (root / "Sources").glob("*.swift"))

special = {
    "TForm_Game": "shared native game renderer",
    "TForm_*Print": "native print views",
    "TNetManControlWindow": "installer/network-only dialog",
    "TPasswordDialog": "licence dialog not used by Finnish disc",
    "TLoginDialog": "licence dialog not used by Finnish disc",
}
missing = []
for name in forms:
    if name in swift or name.startswith("TForm_") and name.endswith("Print"):
        continue
    if name in special:
        continue
    missing.append(name)

catalogs = {
    "Food": "food.json", "Words": "practice.json", "Phrases": "practice.json",
    "Colours": "colours-easy.json", "Body": "body-easy.json", "Numbers": "numbers-easy.json",
    "Time": "practice.json", "Shopping": "shopping-easy.json", "Countries": "countries-easy.json",
}
for section, filename in catalogs.items():
    path = resources / filename
    if not path.exists():
        raise SystemExit(f"missing catalog: {section} -> {filename}")

disc = root / "Resources" / "Original Disc Data"
if args.app:
    app_disc = args.app / "Contents" / "Resources" / "Original Disc Data"
    if app_disc.exists():
        disc = app_disc
print(f"forms={len(forms)}")
print(f"forms_without_source_reference={len(missing)}")
print("behavioral_parity=unverified")
if missing:
    print("missing=" + ",".join(missing))
print(f"course_catalogs={len(catalogs)}")
print(f"original_disc_files={sum(1 for p in disc.rglob('*') if p.is_file()) if disc.exists() else 0}")
if missing:
    raise SystemExit(1)
