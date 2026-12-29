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
alignments = []
# The centre varies by draw and the presenters move independently. Compare
# fixed frame areas, including the corners outside the common button crops.
frame_boxes = dict(header=(0,0,1024,113),left=(0,113,12,768),
                   right=(1012,113,1024,768),base=(0,754,1024,768))
frame_rows = []
def alignment(win, mac, box):
    # Inset so all candidate offsets stay inside the same control crop.
    left, top, right, bottom = box
    ref = win.crop((left+3, top+3, right-3, bottom-3))
    def error(dx, dy):
        candidate = mac.crop((left+3+dx, top+3+dy, right-3+dx, bottom-3+dy))
        return sum(ImageStat.Stat(ImageChops.difference(ref,candidate)).mean)/3
    best, _, x, y = min((error(i,j), abs(i)+abs(j), i,j)
                        for i in range(-3,4) for j in range(-3,4))
    return x,y,round(error(0,0),3),round(best,3)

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
        for control, box in regions.items():
            alignments.append([key,control,*alignment(a,b,box)])
        diff = ImageChops.difference(a,b)
        for side, box in frame_boxes.items():
            patch = diff.crop(box)
            peak = ImageChops.lighter(ImageChops.lighter(patch.getchannel(0),patch.getchannel(1)),patch.getchannel(2))
            mask = peak.point(lambda value: 255 if value > 48 else 0)
            bounds = mask.getbbox()
            extent = (tuple(v+box[i%2] for i,v in enumerate(bounds)) if bounds else ("",)*4)
            frame_rows.append([key, side, round(sum(ImageStat.Stat(patch).mean)/3,3),
                               mask.histogram()[255], *extent])
        x,y = len(rows)%3*780,len(rows)//3*222
        draw.text((x+4,y+3),key+"   Windows / macOS / RGB difference",fill="white")
        for i,img in enumerate((a,b,diff)):
            sheet.paste(img.resize((256,192)),(x+4+i*258,y+21))
        rows.append([key]+[round(sum(ImageStat.Stat(diff.crop(r)).mean)/3,3) for r in regions.values()])
with (folder/"frame.csv").open("w", newline="") as out:
    csv.writer(out).writerows([["game","area","mean","pixels_over_48","x0","y0","x1","y1"],*frame_rows])
sheet.save(folder/"comparison.png")
with (folder/"controls.csv").open("w",newline="") as out:
    csv.writer(out).writerows([["game",*regions],*rows])
with (folder/"alignment.csv").open("w",newline="") as out:
    csv.writer(out).writerows([["game","control","mac_dx","mac_dy","initial","best"],*alignments])

# EUROTALK_ROUND_CAPTURES points to the same folder during --full-score-test.
if any(folder.glob("complete-*.png")):
    with (folder/"rounds.csv").open("w",newline="") as out:
        report = csv.writer(out)
        report.writerow(["question","score","control","mac_dx","mac_dy","initial","best"])
        for question in range(1,11):
            name = f"complete-{question}.png"
            with Image.open(refs / ("win-"+name)) as original:
                if original.size != (3456,2168):
                    raise ValueError(f"Unexpected Windows frame {name}")
                a = original.crop((704,378,2752,1914)).convert("RGB").resize((1024,768))
            with Image.open(folder / name) as native:
                b = native.convert("RGB").resize(a.size)
            for control in ("progress","score"):
                report.writerow([question,5*(question-1),control,*alignment(a,b,regions[control])])
            if question % 2 == 0:
                # The last digit is 5 on these five Windows frames. Exclude
                # the tens digit and the orange rim from the red ink mask.
                def five_extent(frame):
                    x = 931 if question == 2 else 953
                    red, green, _ = frame.crop((x,40,978,90)).split()
                    ink = ImageChops.subtract(red,green).point(lambda v: 255 if v > 120 else 0)
                    bounds = ink.getbbox()
                    if not bounds:
                        raise ValueError(f"No score ink in {name}")
                    return bounds[1]+40, bounds[3]+39
                if five_extent(a) != five_extent(b):
                    raise ValueError(f"{name} Windows {five_extent(a)} vs Mac {five_extent(b)}")

# EUROTALK_MENU_CAPTURES points to this folder during --topic-menu-test.
if any(folder.glob("*Menu.png")):
    buttons = dict(practice=(399,232,484,312), speak=(538,248,643,315),
                   easy=(366,342,515,425), hard=(541,346,638,420),
                   print=(465,454,569,527), help=regions["help"], quit=regions["exit"])
    with (folder/"menus.csv").open("w",newline="") as out:
        report = csv.writer(out)
        report.writerow(["topic","control","mac_dx","mac_dy","initial","best"])
        for topic in "Words Phrases Food Body Shopping Countries Colours Numbers Time".split():
            name = topic+"Menu.png"
            with Image.open(refs / ("win-"+name)) as original:
                if original.size != (3456,2168):
                    raise ValueError(f"Unexpected Windows frame {name}")
                a = original.crop((704,378,2752,1914)).convert("RGB").resize((1024,768))
            with Image.open(folder / name) as native:
                b = native.convert("RGB").resize(a.size)
            for control,box in buttons.items():
                report.writerow([topic,control,*alignment(a,b,box)])

# The outer 12 px at the two skeletons are empty in win-Body-Easy.png.
# Allow isolated interpolation noise but catch a returning presenter base.
for game, area, mean, changed, *extent in frame_rows:
    if game == "Body-Easy" and area in ("left", "right") and changed >= 24:
        raise SystemExit(f"{game} {area} margin differs in {changed} pixels at {extent}")
