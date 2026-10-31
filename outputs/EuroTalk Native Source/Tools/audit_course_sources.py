#!/usr/bin/env python3
"""Compare native course resources directly with the supplied disc data.

Verifies item IDs, both label languages, source-file provenance, visible RGB
pixels and both original recordings. This does not assert runtime parity.
"""
import argparse
import hashlib
import json
import re
from pathlib import Path
from PIL import Image, ImageChops

parser = argparse.ArgumentParser()
parser.add_argument('--disc', required=True, type=Path, help='Disc/data directory')
parser.add_argument('--resources', type=Path, default=Path(__file__).resolve().parents[1] / 'Resources')
args = parser.parse_args()
files = {str(p.relative_to(args.disc)).lower():p for p in args.disc.rglob('*') if p.is_file()}
resources = args.resources
practice = json.loads((resources / 'practice.json').read_text())
food = json.loads((resources / 'food.json').read_text())
sections = dict(practice)
sections['Food'] = {'prefix':'fd','order':sorted(map(int,food)),'items':food}
errors = []
checked_images = set()
counts = {}
audio_count = 0

def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def check_image(asset, context):
    source = asset.get('source')
    name = asset.get('file')
    flag = re.fullmatch(r'country-flag-(\d+)\.png',name or '')
    if source is None and flag:
        index = int(flag.group(1))
        atlas = files.get('interface/countries/practice/flagsx24.png')
        converted = resources / 'assets' / name
        if not 1 <= index <= 24 or atlas is None or not converted.is_file():
            errors.append(context + ': missing flag/atlas'); return
        checked_images.add(('flagsx24 crop ' + str(index),name))
        with Image.open(atlas) as src, Image.open(converted) as dst:
            a = src.convert('RGB').crop(((index-1)*135,0,index*135,80))
            b = dst.convert('RGB')
            if a.size != b.size or ImageChops.difference(a,b).getbbox() is not None:
                errors.append(context + ': flag differs from original atlas')
        return
    if not isinstance(source,str) or not isinstance(name,str):
        errors.append(context + ': invalid image metadata'); return
    key = (source,name)
    if key in checked_images: return
    checked_images.add(key)
    original = files.get(source.lower())
    converted = resources / 'assets' / name
    if original is None or not converted.is_file():
        errors.append(context + ': missing original/prepared image ' + source); return
    if digest(original) != asset.get('sourceSHA256'):
        errors.append(context + ': original source hash mismatch ' + source)
    with Image.open(original) as src, Image.open(converted) as dst:
        # Native preparation changes colour-key alpha only, never artwork RGB.
        a, b = src.convert('RGB'), dst.convert('RGB')
        if a.size != b.size or ImageChops.difference(a,b).getbbox() is not None:
            errors.append(context + ': prepared artwork pixels differ ' + source)

for section, catalog in sections.items():
    prefix = catalog['prefix']
    order = catalog['order']
    counts[section] = len(order)
    if len(set(order)) != len(order): errors.append(section + ': duplicate item IDs')
    for item_id in order:
        context = f'{section}/{item_id}'
        item = catalog['items'].get(str(item_id),{})
        for role, language in [('source',7),('target',13)]:
            asset = item.get(role,{})
            expected = f'sources/{language}source/{prefix}/{prefix}{item_id}.png'
            if asset.get('source','').lower() != expected:
                errors.append(context + ': wrong ' + role + ' label ID')
        for asset in item.values():
            if isinstance(asset,dict) and 'file' in asset: check_image(asset,context)
        for voice in ['m','f']:
            name = f'{voice}{prefix}{item_id}.aif'
            original = files.get(f'targets/target13/{prefix}/{name}')
            copied = resources / 'audio' / name
            audio_count += 1
            if original is None or not copied.is_file() or digest(original) != digest(copied):
                errors.append(context + ': recording differs/missing ' + name)

general_audio = 0
def check_general_audio(name, originals):
    global general_audio
    general_audio += 1
    copied = resources / 'audio' / name
    if not copied.is_file() or not originals or digest(copied) not in {digest(p) for p in originals}:
        errors.append('Game feedback recording differs/missing: ' + name)

for voice in ['m','f']:
    for kind in ['yes','no']:
        for number in range(1,5):
            name = f'{voice}{kind}{number}.aif'
            original = files.get('targets/target13/common/' + name)
            check_general_audio(name,[original] if original else [])
    for number in range(51):
        name = f'{voice}sc{number}.aif'
        original = files.get('targets/target13/sc/' + name)
        check_general_audio(name,[original] if original else [])
for name in ['7help1.mp3','7help2.mp3','7help3.mp3','7wdone.mp3']:
    original = files.get('sources/7source/general/aif/' + name)
    check_general_audio(name,[original] if original else [])
effects = ['spin.wav','click.wav','pop.wav','bing.wav','dingding.wav','gong.wav',
           'camera.wav','cashtill.wav','sparkfx.wav','applause.wav'] + [f'pot{i}.wav' for i in range(1,7)]
for name in effects:
    originals = [path for relative,path in files.items() if relative.startswith('interface/') and relative.rsplit('/',1)[-1] == name]
    check_general_audio(name,originals)

report = {'sections':counts,'items':sum(counts.values()),'uniqueImages':len(checked_images),'recordings':audio_count,
          'gameFeedbackRecordings':general_audio,'errors':errors,'runtimeParityVerified':False}
print(json.dumps(report,ensure_ascii=False,indent=2))
if errors or report['items'] != 275 or audio_count != 550: raise SystemExit(1)
