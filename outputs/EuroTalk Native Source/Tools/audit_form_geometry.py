#!/usr/bin/env python3
"""Compare static controls against recovered Delphi forms, before runtime overrides."""
import argparse
import json
from pathlib import Path

parser = argparse.ArgumentParser()
parser.add_argument('--forms', type=Path, required=True, help='Recovered Windows/forms directory')
parser.add_argument('--native', type=Path, default=Path(__file__).resolve().parents[1] / 'Resources/forms.json')
args = parser.parse_args()
native = {key.upper(): value for key, value in json.loads(args.native.read_text()).items()}
original = {p.stem.upper(): p for p in args.forms.glob('*.json')}
if not original or original.keys() != native.keys():
    raise SystemExit(f'Form inventory mismatch: {original.keys() ^ native.keys()}')

fields = {'Left', 'Top', 'Width', 'Height', 'Tag', 'Visible', 'Enabled'}
counts = [0, 0]

def compare(path, src, dst):
    counts[0] += 1
    for key in ('name', 'className', 'childPosition'):
        if src.get(key) != dst.get(key):
            raise SystemExit(f'{path} {key}: {src.get(key)} != {dst.get(key)}')
    for key in src['properties']:
        if key in fields or key.startswith('On'):
            counts[1] += 1
            if src['properties'].get(key) != dst['properties'].get(key):
                raise SystemExit(f'{path} {key} mismatch')
    # The native tree includes additional controls from Delphi base classes.
    # Match explicit overrides by name within their original parent.
    children = {node['name'].lower(): node for node in dst['children']}
    for child in src['children']:
        name = child['name']
        if name.lower() not in children:
            raise SystemExit(f'{path}/{name} missing')
        compare(path + '/' + name, child, children[name.lower()])

for name, file in original.items():
    compare(name, json.loads(file.read_text()), native[name])
print(f'{len(native)} forms, {counts[0]} declared nodes and {counts[1]} static properties match')
