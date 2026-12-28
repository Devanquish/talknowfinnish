"""Audit actual packaged speaker alpha against Words Easy and Phrases Easy text."""
import json
import sys
from pathlib import Path
from PIL import Image, ImageChops

resources = Path(__file__).resolve().parents[2] / "EuroTalk Finnish — Talk Now.app/Contents/Resources"
video = resources / "video"
form = json.loads((resources/"forms.json").read_text())["TForm_WordsEasy"]
nodes = {c["name"]:c["properties"] for c in form["children"][0]["children"]}
def rect(name):
    p = nodes[name]
    return tuple(p[k] for k in ("Left","Top","Width","Height"))

# Union across every frame and every visible label position. This deliberately
# includes poses outside Speak, so zero intersection also covers idle callbacks.
frames = 0
for actor,info in json.loads((video/"manifest.json").read_text()).items():
    male = actor.startswith("m")
    x,y,w,h = rect("EtCM_"+("Male" if male else "Female")+"Speaker")
    merged = Image.new("L",(w,h))
    for index in range(info["count"]):
        with Image.open(video/actor/f"{index:04d}.png") as frame:
            assert frame.size == merged.size and "A" in frame.getbands()
            merged = ImageChops.lighter(merged,frame.getchannel("A"))
    frames += info["count"]
    # Cover hides the left preview rows before the male prompt starts.
    for slot in (range(5,9) if male else range(1,5)):
        left,top,width,height = rect("DIBI_Word"+str(slot))
        assert (width,height)==(300,24)
        zone = merged.crop((left-x,top-y,left-x+width,top-y+height))
        if zone.getbbox():
            raise ValueError(f"{actor} overlaps row {slot}")
print(frames,"frames clear of active text rows")

folder = Path(sys.argv[1])
for topic in ("Words","Phrases"):
    for n,phase in enumerate(("preview-1","preview-2","preview-3","preview","question"),1):
        key = topic+"-"+phase
        def read(suffix):
            return Image.open(folder/(key+suffix+".png")).convert("RGB")
        image = read("")
        diff = ImageChops.difference(image,read("-hidden"))
        scale = image.width // 1024
        def region(name):
            x,y,w,h = rect(name)
            return diff.crop((x*scale,y*scale,(x+w)*scale,(y+h)*scale))
        speaker = "Male" if n == 5 else "Female"
        if not region("EtCM_"+speaker+"Speaker").getbbox():
            raise ValueError(key+" missing presenter")
        for slot in (range(5,9) if n==5 else range(1,n+1)):
            if region("DIBI_Word"+str(slot)).getbbox():
                raise ValueError(f"{key} changed row {slot}")
        print(key,"passed")
