"""Measure Words/Phrases Hard artwork separately from its fixed black frame."""
from collections import Counter
from pathlib import Path
import sys
from PIL import Image, ImageChops, ImageStat

folder = Path(sys.argv[1]).resolve()
disc = Path(__file__).resolve().parents[2] / "EuroTalk Data/Disc/data/interface"


def difference(a, b):
    return ImageStat.Stat(ImageChops.difference(a, b)).mean[0]


def check(path, windows, cards):
    with Image.open(path) as source:
        if windows:
            if source.size != (3456, 2168):
                raise ValueError(path)
            source = source.crop((704, 378, 2752, 1914))
        frame = source.convert("L").resize((1024, 768))
    ids, shifts = [], Counter()
    for y in (131, 277):
        for x in (57, 241, 424, 608, 792):
            patch = frame.crop((x+6, y+6, x+170, y+130))
            _, number = min((difference(patch, art.crop((7,7,171,131))), i) for i,art in cards.items())
            ids.append(number)
            _, dx, dy = min((difference(patch, cards[number].crop((6+i,6+j,170+i,130+j))),i,j)
                            for i in range(-1,3) for j in range(-1,3))
            shifts[dx, dy] += 1
    if len(set(ids)) != 10:
        raise ValueError((path, ids))
    return shifts


for topic, sub, prefix, count in [("Words","firstwords","fw",44),("Phrases","phrases","use",30)]:
    cards = {}
    for i in range(1,count+1):
        with Image.open(disc/sub/"images"/f"{prefix}{i}.png") as art:
            cards[i] = art.convert("L").resize((176,137))
    refs = [f"win-complete-{i}.png" for i in range(1,11)] if topic == "Words" else ["win-Phrases-Hard.png"]
    for win, paths in [(True,[folder.parent/name for name in refs]),(False,[folder/f"{topic}-Hard.png"])]:
        shifts = Counter()
        for path in paths:
            shifts.update(check(path,win,cards))
        print(topic, "Windows" if win else "macOS", shifts)
        if shifts != Counter({(1,1):10*len(paths)}):
            raise SystemExit(f"Unexpected artwork alignment in {topic}")
