"""Inspect paired --game-layout-test frames generated with EUROTALK_COMPARE_SPEAKERS=1."""
import csv
import json
from pathlib import Path
import sys
from PIL import Image, ImageChops

folder = Path(sys.argv[1])
rows = []
for topic in "Words Phrases Food Body Shopping Countries Colours Numbers Time".split():
    for mode in ("Easy","Hard"):
        key = topic+"-"+mode
        with Image.open(folder/(key+".png")) as shown, Image.open(folder/(key+"-hidden.png")) as hidden:
            diff = ImageChops.difference(shown.convert("RGB"),hidden.convert("RGB"))
        scale = diff.width/1024
        if not diff.getbbox():
            raise ValueError(key+" has no visible speaker change")
        if key == "Colours-Hard":
            if not diff.crop(tuple(round(v*scale) for v in (805,450,975,675))).getbbox():
                raise ValueError("Missing presenter on the right of the gallery")
        areas = json.loads((folder/(key+".json")).read_text())
        for name,*box in areas:
            rect = tuple(round(float(c)*scale) for c in box)
            crop = diff.crop(rect)
            mask = ImageChops.lighter(ImageChops.lighter(*crop.split()[:2]),crop.getchannel("B"))
            changed = sum(mask.histogram()[1:])
            rows.append([key,name,changed,mask.width*mask.height])
            if changed:
                print(key,name,changed,mask.getbbox())
with (folder/"answers.csv").open("w",newline="") as out:
    csv.writer(out).writerows([["game","target","pixels_changed","pixels_total"],*rows])
print(len(rows),"answer regions,",sum(bool(r[2]) for r in rows),"with differences")
if any(row[2] for row in rows):
    raise ValueError("Check speaker overlap in answers.csv")
