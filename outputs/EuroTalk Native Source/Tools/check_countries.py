"""Identify country flags, map prompts and successive pin placements in lesson captures."""
import json
import sys
import struct
from pathlib import Path
from PIL import Image, ImageChops, ImageStat

root = Path(__file__).resolve().parents[1]
folder = Path(sys.argv[1]).resolve()
disc = root.parent/"EuroTalk Data/Disc/data/interface/countries"
pins = {int(k):v for k,v in json.loads((root/"Resources/country-pins.json").read_text()).items()}


# TalkNow.exe table used by the Countries Hard pin animation.
exe = (root.parent/"EuroTalk Source Recovery/Windows/TalkNow.exe").read_bytes()
original = {i+1:list(struct.unpack_from("<II",exe,0x14e838+i*8)) for i in range(24)}
if pins != original:
    raise ValueError("Country coordinates differ from Windows")


def load(path):
    with Image.open(path) as image:
        return image.convert("RGB")


flags = {i:load(disc/f"images/cy{i}.png") for i in pins}
maps = {i:load(disc/f"easy/maps/map{i}.PNG") for i in pins}


def identify(frame, x, y, images):
    w,h = images[1].size
    patch = frame.crop((x,y,x+w,y+h))
    ranked = sorted((sum(ImageStat.Stat(ImageChops.difference(patch, ref)).mean)/3,i)
                    for i,ref in images.items())
    if ranked[0][0] >= ranked[1][0]*.85:
        raise ValueError((path, x, y, ranked[:2]))
    return ranked[0][1]


for mode in ("Easy","Hard"):
    easy = mode == "Easy"
    seen = set()
    for q in range(11):
        path = folder/f"Countries-{mode}-{q}.png" if q else folder.parent/f"win-Countries-{mode}.png"
        frame = load(path)
        if not q:
            frame = frame.crop((704,378,2752,1914))
        frame = frame.resize((1024,768))
        choices = [identify(frame,x,169 if easy else 161,flags)
                   for x in ([138,342,546,750] if easy else [136,341,545,750])]
        if len(set(choices)) != 4:
            raise ValueError((path,choices))
        if easy:
            answer = identify(frame,364,411,maps)
            if answer not in choices or answer in seen:
                raise ValueError((path,answer,choices))
            if q:
                seen.add(answer)
        elif q > 1:
            diff = ImageChops.difference(frame,previous)
            box = diff.crop((310,315,710,595)).convert("L").point(lambda x:255 if x>40 else 0).getbbox()
            if box is None:
                raise ValueError((path,"missing pin"))
            left,top,right,bottom = box
            candidates = [i for i in prior if i not in seen and
                          original[i] == [left+310,top+315]]
            if len(candidates) != 1 or right-left != 15 or bottom-top != 29:
                raise ValueError((path,"unexpected pin",box,prior))
            seen.add(candidates[0])
        previous,prior = frame,choices
    print(mode, "44 flag matches including Windows start,", len(seen), "distinct map targets")
