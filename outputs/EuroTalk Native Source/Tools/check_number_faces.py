"""Cross-check --number-rounds-test captures against disc numerals and Windows table."""
from pathlib import Path
import json
import sys
from PIL import Image, ImageChops, ImageStat

folder = Path(sys.argv[1]).resolve()
disc = Path(__file__).resolve().parents[2]/"EuroTalk Data/Disc/data/interface/numbers/easy/table"
digits = {i:Image.open(disc/f"{i}.png").convert("RGB") for i in range(1,21)}


def distance(a,b):
    return sum(ImageStat.Stat(ImageChops.difference(a,b)).mean)/3


for mode in ("Easy","Hard"):
    with Image.open(folder.parent/f"win-Numbers-{mode}.png") as source:
        reference = source.crop((704,378,2752,1914)).convert("RGB").resize((1024,768))
    errors = []
    for q in range(1,11):
        path = folder/f"{mode}-{q}.png"
        cells = json.loads(path.with_suffix(".json").read_text())
        answer, = cells.pop()
        with Image.open(path) as source:
            frame = source.convert("RGB").resize((1024,768))
        read = []
        for expected,x,y,w,h in cells:
            patch = frame.crop((x,y,x+w,y+h))
            if mode == "Easy":
                matches = sorted((distance(patch, art),i) for i,art in digits.items())
                err, value = matches[0]
                if value != expected or err >= matches[1][0]:
                    raise ValueError((path,expected,matches[:2]))
            else:
                # PaintBox1..20 on the original trapezoidal board, in row order.
                rows = [([414,463,512,561],215,45,23), ([406,459,511,564],239,49,26),
                        ([398,455,512,569],268,53,33), ([387,450,512,575],302,58,40),
                        ([375,443,512,580],343,63,48)]
                board = [(left,top,width,height) for xs,top,width,height in rows for left in xs]
                value = board.index((x,y,w,h))+1
                if value != expected:
                    raise ValueError((path,expected,value))
                err = distance(patch,reference.crop((x,y,x+w,y+h)))
            if err > (15 if mode == "Easy" else 5):
                raise ValueError((path, expected, err))
            errors.append(err)
            read.append(value)
        if read.count(answer) != 1 or len(set(read)) != (4 if mode=="Easy" else 20):
            raise ValueError((path,read,answer))
    print(mode,len(errors),max(errors))
