"""Read the Colours lesson captures against original palette and car assets."""
import io
import json
from pathlib import Path
import sys
from PIL import ImageCms, Image, ImageChops, ImageStat

folder = Path(sys.argv[1]).resolve()
root = Path(__file__).resolve().parents[1]
disc = root.parent/"EuroTalk Data/Disc/data/interface/colours"
gallery = {}
buttons = {}


def controls(node):
    p = node["properties"]
    for prefix,store in [("DIBImage",gallery),("DIBButton",buttons)]:
        suffix = node["name"].removeprefix(prefix)
        if suffix.isdigit():
            x,y = p["Left"],p["Top"]
            store[int(suffix)] = (x+10,y+10,x+p["Width"]-10,y+p["Height"]-10)
    for child in node["children"]:
        controls(child)


controls(json.loads((root/"Resources/forms.json").read_text())["TForm_ColoursHard"])


def error(a,b,mask=None):
    return sum(ImageStat.Stat(ImageChops.difference(a,b),mask).mean)/3


def read(mode,q):
    name = f"Colours-{mode}"
    path = folder/f"{name}-{q}.png" if q else folder.parent/f"win-{name}.png"
    with Image.open(path) as image:
        if not q:
            image = image.crop((704,378,2752,1914))
        small = image.convert("RGB").resize((1024,768))
        profile = ImageCms.ImageCmsProfile(io.BytesIO(image.info["icc_profile"]))
        return ImageCms.profileToProfile(small,profile,ImageCms.createProfile("sRGB"))


def template(path):
    art = Image.open(path).convert("RGB")
    return art,art.convert("L").point(lambda x:255 if x<250 else 0)


colours = {i:template(disc/f"easy/colours/co{i}.png") for i in range(1,13)}
cars = {i:template(disc/f"hard/cars/car{i}b.png") for i in range(1,13)}
ref = read("Hard",0)
background = Image.open(disc/"hard/colhardbg.png").convert("RGB")
seen = set()
for q in range(11):
    easy,hard = read("Easy",q),read("Hard",q)
    ids = []
    for x,y in [(526,448),(398,449),(454,539),(326,539)]:
        patch = easy.crop((x,y,x+128,y+91))
        best = sorted((error(patch,*v),i) for i,v in colours.items())
        if best[0][0] >= best[1][0]*.85:
            raise ValueError((q,best[:2]))
        ids.append(best[0][1])
    photo = hard.crop((321,97,688,345))
    rank = sorted((error(photo,*v),i) for i,v in cars.items())
    if len(set(ids)) != 4 or rank[0][0] > 12 or rank[0][0] >= rank[1][0]*.85:
        raise ValueError((q,ids,rank[:2]))
    target = rank[0][1]
    filled = {i for i,box in gallery.items() if error(hard.crop(box),background.crop(box)) > 20}
    if len(filled) != 2+max(0,q-1) or target in filled:
        raise ValueError((q,target,filled))
    if q > 1 and filled != previous | {last}:
        raise ValueError((q,"wrong gallery slot",filled,last))
    for i,box in buttons.items():
        # A simulated click leaves hover artwork on the previous answer.
        if q > 1 and i == last:
            continue
        if error(hard.crop(box),ref.crop(box)) > 5:
            raise ValueError((q,"unexpected colour button",i))
    if q:
        seen.add(target)
    last,previous = target,filled
if len(seen) != 10:
    raise ValueError(seen)
print("40 shuffled colours, 10 car targets and nine gallery transitions passed")
