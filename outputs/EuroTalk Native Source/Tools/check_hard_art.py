"""Measure Words/Phrases Hard artwork separately from its fixed black frame."""
from collections import Counter
from pathlib import Path
import sys
from PIL import Image, ImageChops, ImageStat

folder = Path(sys.argv[1]).resolve()
disc = Path(__file__).resolve().parents[2] / "EuroTalk Data/Disc/data/interface"


def difference(a, b):
    return ImageStat.Stat(ImageChops.difference(a, b)).mean[0]


def check(path, windows, cards, labels, prefix):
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
            matches = sorted((difference(patch, art.crop((7,7,171,131))), i) for i,art in cards.items())
            error, number = matches[0]
            if error >= matches[1][0] * .9:
                raise ValueError((path, x, y, "ambiguous picture", matches[:2]))
            ids.append(number)
            _, dx, dy = min((difference(patch, cards[number].crop((6+i,6+j,170+i,130+j))),i,j)
                            for i in range(-1,3) for j in range(-1,3))
            shifts[dx, dy] += 1
    if len(set(ids)) != 10:
        raise ValueError((path, ids))
    target = frame.crop((362,508,662,532)).point(lambda v: 255 if v < 140 else 0)
    def match(label):
        both = ImageChops.darker(target,label).histogram()[255]
        either = ImageChops.lighter(target,label).histogram()[255]
        return both / max(1,either)
    ranked = sorted(((match(label), n) for n,label in labels.items()),reverse=True)
    score, answer = ranked[0]
    if score < .65 or score <= ranked[1][0] or answer not in ids:
        raise ValueError((path, ids, ranked[:2]))
    if prefix == "fw" and set(ids).intersection({4,5,6,7,11}):
        raise ValueError((path, "excluded word", ids))
    return shifts, answer, score


for topic, sub, prefix, count in [("Words","firstwords","fw",44),("Phrases","phrases","use",30)]:
    cards, labels = {}, {}
    for i in range(1,count+1):
        with Image.open(disc.parent/"sources"/"13source"/prefix/f"{prefix}{i}.png") as label:
            labels[i] = label.convert("L").point(lambda v: 255 if v < 140 else 0)
        with Image.open(disc/sub/"images"/f"{prefix}{i}.png") as art:
            cards[i] = art.convert("L").resize((176,137))
    refs = [f"win-complete-{i}.png" for i in range(1,11)] if topic == "Words" else ["win-Phrases-Hard.png"]
    native = ([folder/f"{topic}-Hard-{i}.png" for i in range(1,11)]
              if (folder/f"{topic}-Hard-1.png").exists() else [folder/f"{topic}-Hard.png"])
    for win, paths in [(True,[folder.parent/name for name in refs]),(False,native)]:
        shifts = Counter()
        answers, scores = [], []
        for path in paths:
            offsets, answer, score = check(path,win,cards,labels,prefix)
            shifts.update(offsets)
            answers.append(answer)
            scores.append(score)
        if len(set(answers)) != len(paths):
            raise ValueError((topic, "repeated target", answers))
        print(topic, "Windows" if win else "macOS", shifts, "targets", answers, "minimum overlap",round(min(scores),3))
        if shifts != Counter({(1,1):10*len(paths)}):
            raise SystemExit(f"Unexpected artwork alignment in {topic}")
