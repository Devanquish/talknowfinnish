"""Decode the four visible answer labels per Words/Phrases Easy question, Russian source."""
from pathlib import Path
import sys
from PIL import Image, ImageChops

folder = Path(sys.argv[1]).resolve()
source = Path(__file__).resolve().parents[2] / "EuroTalk Data/Disc/data/sources/7source"


def mask(image):
    return image.convert("L").point(lambda v: 255 if v < 140 else 0)


def similarity(a, b):
    return ImageChops.darker(a,b).histogram()[255] / max(1,ImageChops.lighter(a,b).histogram()[255])


for topic, prefix, count in [("Words","fw",44),("Phrases","use",30)]:
    labels = {}
    for i in range(1,count+1):
        with Image.open(source/prefix/f"{prefix}{i}.png") as art:
            labels[i] = mask(art)
    scores = []
    for q in range(11):
        path = folder / f"{topic}-Easy-{q}.png"
        if not q:
            path = folder.parent / ("win-first-real.png" if topic=="Words" else "win-Phrases-Easy.png")
        with Image.open(path) as capture:
            if not q:
                if capture.size != (3456,2168):
                    raise ValueError(path)
                capture = capture.crop((704,378,2752,1914))
            frame = capture.convert("L").resize((1024,768))
        ids = []
        for y in (297,354,409,465):
            patch = mask(frame.crop((499,y,799,y+24)))
            ranked = sorted(((similarity(patch, label),i) for i,label in labels.items()),reverse=True)
            score, answer = ranked[0]
            if score < .65 or score <= ranked[1][0]:
                raise ValueError((path, y, ranked[:2]))
            ids.append(answer)
            scores.append(score)
        if len(set(ids)) != 4 or (topic == "Words" and set(ids) & {4,5,6,7,11}):
            raise ValueError((path, ids))
    print(topic,len(scores),"labels, minimum overlap",round(min(scores),3))
