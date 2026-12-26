#!/usr/bin/env python3
"""Compare the Finnish disc's Windows Seq handlers and native practice orders."""
import json
import re
import struct
import sys
from pathlib import Path

project = Path(__file__).resolve().parents[1]
windows = Path(sys.argv[1]) if len(sys.argv) > 1 else project.parent / 'EuroTalk Source Recovery/Windows'
exe = (windows / 'TalkNow.exe').read_bytes()
classes = {c['name']: int(c['vmt'], 16) for c in json.loads((windows / 'classes.json').read_text())}
catalog = json.loads((project / 'Resources/practice.json').read_text())
swift = (project / 'Sources/Practice.swift').read_text()
# These addresses apply only to the reviewed Delphi build.
def read(address, count=1):
    if 0x401000 <= address < 0x54a300:
        offset = address - 0x400c00
    elif 0x54b000 <= address < 0x553048:
        offset = address - 0x401800
    else:
        raise ValueError(hex(address))
    return list(struct.unpack_from(f'<{count}I', exe, offset))

handlers = dict(Food=0x4e9d2c, Words=0x4fe4c8, Body=0x514558, Countries=0x5155c8,
                Colours=0x5170b4, Numbers=0x5179c8, Time=0x519a34, Shopping=0x520850)
for topic, handler in handlers.items():
    if read(classes[f'TForm_{topic}Practice'] + 0x104) != [handler]:
        sys.exit(f'Unrecognized Windows handler for {topic}')

# Seq increments the selected index directly in these forms. Phrases shares
# WordsPractice. This comparison uses the unfiltered Russian source language.
expected = {k: list(range(1, n+1)) for k, n in
            dict(Food=41, Words=44, Phrases=30, Colours=12, Countries=24).items()}
expected.update(Numbers=list(range(21)), Body=read(0x54fe14,18),
                Shopping=read(0x5500f8,49), Time=read(0x54fe5c,72)[1::2])
actual = {k: v['order'] for k, v in catalog.items()}
actual['Food'] = sorted(map(int,json.loads((project / 'Resources/food.json').read_text())))
actual['Body'] = json.loads(re.search(r'let sequence = (\[[0-9, ]+\])', swift).group(1))
for topic, ids in expected.items():
    if actual[topic] != ids:
        sys.exit(f'{topic}: expected {ids}, found {actual[topic]}')
    print(f'{topic}: {len(ids)} matched')
