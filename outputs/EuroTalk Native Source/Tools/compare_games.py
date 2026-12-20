"""Compare 18 native game captures with the local Windows reference set (Pillow)."""
import csv
from pathlib import Path
import sys
from PIL import Image, ImageChops, ImageDraw, ImageStat

folder = Path(sys.argv[1]).resolve()
refs = folder.parent
regions = dict(score=(926,34,978,99), progress=(39,30,380,86),
               help=(15,698,78,764), replay=(465,675,555,760), exit=(944,698,1009,765))
sheet = Image.new("RGB",(3*780,6*222),"#191928")
draw = ImageDraw.Draw(sheet)
rows = []
for topic in "Words Phrases Food Body Shopping Countries Colours Numbers Time".split():
    for mode in ("Easy","Hard"):
        key = topic+"-"+mode
        ref = {"Words-Easy":"first-real","Words-Hard":"hard-real"}.get(key,key)
        with Image.open(refs / ("win-"+ref+".png")) as win:
            if win.size != (3456,2168):
                raise ValueError(f"Check Windows crop for {ref} at {win.size}")
            a = win.crop((704,378,2752,1914)).convert("RGB").resize((1024,768))
        with Image.open(folder / (key+".png")) as mac:
            b = mac.convert("RGB").resize(a.size)
        diff = ImageChops.difference(a,b)
        x,y = len(rows)%3*780,len(rows)//3*222
        draw.text((x+4,y+3),key+"   Windows / macOS / RGB difference",fill="white")
        for i,img in enumerate((a,b,diff)):
            sheet.paste(img.resize((256,192)),(x+4+i*258,y+21))
        rows.append([key]+[round(sum(ImageStat.Stat(diff.crop(r)).mean)/3,3) for r in regions.values()])
sheet.save(folder/"comparison.png")
with (folder/"controls.csv").open("w",newline="") as out:
    csv.writer(out).writerows([["game",*regions],*rows])
