"""Decode shuffled food, shopping and body choices from --scene-rounds-test."""
import io
import json
from pathlib import Path
import sys
from PIL import Image, ImageChops, ImageCms, ImageStat

folder = Path(sys.argv[1]).resolve()
disc = Path(__file__).resolve().parents[2]/"EuroTalk Data/Disc/data/interface"
for topic, pattern, count in [("Food","food/smallimages/fd{}.png",41),
                              ("Shopping","shopping/smallimages/{}.png",41),
                              ("Body","body/easy/jars/fg{}.png",10)]:
    templates = {}
    for i in range(1,count+1):
        art = Image.open(disc/pattern.format(i)).convert("RGB")
        # TFORM_FOODEASY.DIBI_Item1..4 have Stretch=true. fd41 is 125x107.
        if topic == "Food":
            art = art.resize((125,130))
        templates[i] = art, art.convert("L").point(lambda x:255 if x<245 else 0)
    scores = []
    for q in range(1,11):
        path = folder/f"{topic}-Easy-{q}.png"
        cells = json.loads(path.with_suffix(".json").read_text())
        answer, = cells.pop()
        with Image.open(path) as image:
            profile = ImageCms.ImageCmsProfile(io.BytesIO(image.info["icc_profile"]))
            frame = ImageCms.profileToProfile(image.convert("RGB").resize((1024,768)),profile,ImageCms.createProfile("sRGB"))
        choices = []
        for expected,x,y,w,h in cells:
            patch = frame.crop((x,y,x+w,y+h))
            def difference(i):
                ref,mask = templates[i]
                return sum(ImageStat.Stat(ImageChops.difference(patch,ref),mask).mean)/3
            ranked = sorted((difference(i),i) for i in templates)
            score,number = ranked[0]
            if number != expected or score >= ranked[1][0]:
                raise ValueError((path,expected,ranked[:2]))
            choices.append(number)
            scores.append(score)
        if len(set(choices)) != 4 or choices.count(answer)!=1:
            raise ValueError((path,choices,answer))
    print(topic,len(scores),max(scores))
