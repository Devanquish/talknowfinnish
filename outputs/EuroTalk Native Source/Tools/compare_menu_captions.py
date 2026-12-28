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
# Split the actual non-white disc pixels, excluding nearby button shadows.
art = Image.open(original).convert("RGB").resize((604,480),Image.Resampling.NEAREST)
labels = dict(practice=(0,0,270,120), speak=(270,0,604,120),
              easy=(0,120,270,330), hard=(270,120,604,330), print=(0,330,604,480))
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
        # These two forms override the common caption position.
        x,y = {"Colours":(738,634),"Countries":(732,612)}.get(topic,(730,620))
        for label,box in labels.items():
            left,top,right,bottom = box
            area = (x+left,y+top,x+right,y+bottom)
            ref = art.crop(box)
            ink = ref.convert("L").point(lambda v:255 if v < 255 else 0)
            count = ink.histogram()[255]
            def error(frame):
                diff = ImageChops.difference(frame.crop(area),ref)
                return max(ImageChops.multiply(channel,ink).getextrema()[1] for channel in diff.split())
            rows.append([topic,label,count,error(win),error(mac)])
with (folder/"captions.csv").open("w",newline="") as out:
    csv.writer(out).writerows([["topic","caption","ink_pixels","windows_max_rgb_error","mac_max_rgb_error"],*rows])
if any(not count or w > 1 or m > 1 for _,_,count,w,m in rows):
    raise ValueError("Check caption artwork and positioning in captions.csv")
print(len(rows),"labels,",sum(row[2] for row in rows),"ink pixels checked")
