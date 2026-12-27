"""Compare Russian captions on the original 2x captures, without resampling."""
from pathlib import Path
import csv
import hashlib
import json
import sys
from PIL import Image, ImageChops, ImageFilter

folder = Path(sys.argv[1]).resolve()
base = Path(__file__).resolve().parents[1]
resources = base.parent / "EuroTalk Finnish — Talk Now.app/Contents/Resources"
forms = json.loads((resources/"forms.json").read_text())
source = "sources/7source/general/submenu.png"
original = resources/"Original Disc Data/data"/source
digest = hashlib.sha256(original.read_bytes()).hexdigest()
labels = dict(practice=(380,314,497,336), speak=(502,314,672,336),
              easy=(390,424,492,446), hard=(531,424,643,446), print=(406,531,617,552))

def mask(im, threshold=155):
    return im.convert("L").point(lambda x:255 if x<threshold else 0)

def count(im):
    return im.histogram()[255]

rows = []
for topic in "Words Phrases Food Body Shopping Countries Colours Numbers Time".split():
    name = topic+"Menu"
    asset = forms["TForm_"+name]["imageLists"]["DIBVIL_General"][1]
    if asset["source"] != source or asset["sourceSHA256"] != digest:
        raise ValueError(name+" caption source mismatch")
    with Image.open(folder.parent/("win-"+name+".png")) as w, Image.open(folder/(name+".png")) as m:
        if w.size != (3456,2168) or m.size != (2048,1536):
            raise ValueError(name+" capture scale")
        win = w.crop((704,378,2752,1914)).convert("RGB")
        mac = m.convert("RGB")
        for label,box in labels.items():
            crops = [im.crop(tuple(2*x for x in box)) for im in (win,mac)]
            a,b = map(mask,crops)
            # Verify dark strokes survive, allowing lighter antialiased edges.
            for src,dst in (crops,crops[::-1]):
                if ImageChops.subtract(mask(src,120),mask(dst,220)).getbbox():
                    raise ValueError(f"{name} {label} stroke absent at corresponding pixel")
            if not a.getbbox() or not b.getbbox():
                raise ValueError(name+" missing "+label)
            delta = max(abs(x-y) for x,y in zip(a.getbbox(),b.getbbox()))
            overlap = count(ImageChops.darker(a,b))/count(ImageChops.lighter(a,b))
            missing = count(ImageChops.subtract(a,b.filter(ImageFilter.MaxFilter(3))))
            extra = count(ImageChops.subtract(b,a.filter(ImageFilter.MaxFilter(3))))
            rows.append([topic,label,delta,round(overlap,4),missing,extra])
with (folder/"captions.csv").open("w",newline="") as out:
    csv.writer(out).writerows([["topic","caption","max_edge_delta_2x","ink_iou","missing_beyond_1px","extra_beyond_1px"],*rows])
print(len(rows),max(r[2] for r in rows),min(r[3] for r in rows))
