"""Read the Finnish TalkNow.exe quiz tables and check the matching disc assets."""
import json
import struct
import sys
from pathlib import Path
from PIL import Image, ImageChops

root = Path(__file__).resolve().parents[1]
disc = root.parent / 'EuroTalk Data/Disc/data'
resources = Path(sys.argv[1]) if len(sys.argv) > 1 else root / 'Resources'
exe = (root.parent / 'EuroTalk Source Recovery/Windows/TalkNow.exe').read_bytes()
pe = struct.unpack_from('<I', exe, 60)[0]
assert exe[pe:pe+4] == b'PE\0\0'
base = struct.unpack_from('<I', exe, pe+52)[0]
sections = pe + 24 + struct.unpack_from('<H', exe, pe+20)[0]
ranges = [struct.unpack_from('<III', exe, sections+40*i+12)
          for i in range(struct.unpack_from('<H', exe, pe+6)[0])]


def read(address, length):
    for rva, size, offset in ranges:
        start = address - base - rva
        if 0 <= start <= size - length:
            return exe[offset+start:offset+start+length]
    raise ValueError(hex(address))


def table(address):
    return struct.unpack('<8I', read(address, 32))


def string(address):
    length = struct.unpack('<I', read(address-4, 4))[0]
    return read(address, length).decode('ascii')


for mapping, names, counts, filters in [(0x54fb74,0x54fb84,0x54fba4,0x4fc3d4),
                                       (0x54fc4c,0x54fc5c,0x54fc7c,0x504c9c)]:
    assert list(read(mapping,9)) == [9,0,1,2,4,5,6,7,8]
    prefixes = [string(p).lower() for p in table(names)]
    assert prefixes == ['fw','fd','co','fg','sc','t','sh','cy']
    totals = table(counts)
    assert totals == (44,41,12,18,20,36,49,24)
    assert [string(filters+d) for d in (0,20,36,52)] == ['0405060711','1617','020312','0306']
assert string(0x546ce0) == '0405060711' and string(0x546cf4) == '1617'

catalog = json.loads((resources / 'quiz.json').read_text())
for category, (prefix, count) in enumerate(zip(prefixes, totals), 1):
    entries = catalog[str(category)]
    assert {int(x) for x in entries if x.isdecimal()} == set(range(1, count+1))
    for number in range(1, count+1):
        item = entries[str(number)]
        path = f'interface/memory/pics/{prefix}/{prefix}{number}.png'
        assert item['source'].lower() == path, path
        original = Image.open(disc / path).convert('RGB')
        copy = Image.open(resources / 'assets' / item['file']).convert('RGB')
        assert original.size == copy.size and not ImageChops.difference(original,copy).getbbox(), path
        name = f'm{prefix}{number}.aif'
        assert (disc / 'targets/target13' / prefix / name).read_bytes() == (resources / 'audio' / name).read_bytes(), name
print('Both Windows tables, exclusion lists and',sum(totals),'image/audio pairs verified')
