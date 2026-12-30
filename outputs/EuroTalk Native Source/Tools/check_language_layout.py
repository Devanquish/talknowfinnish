"""Check --language-test snapshots against Windows and the disc language strip."""
from pathlib import Path
import sys
from PIL import Image, ImageChops, ImageStat

outputs = Path(__file__).resolve().parents[2]
folder = Path(sys.argv[1])


def error(a, b):
    assert a.size == b.size
    return sum(ImageStat.Stat(ImageChops.difference(a, b)).mean) / 3


def screen(name):
    with Image.open(folder / (name + ".png")) as im:
        return im.convert("RGB").resize((1024, 768))


first = screen("language-american")
with Image.open(outputs / "WindowsReview/win-language.png") as original:
    win = original.convert("RGB").crop((704, 378, 2752, 1914)).resize(first.size)
print("Windows first page", error(first, win))
assert error(first, win) < 1
strip = Image.open(outputs / "EuroTalk Data/Disc/data/sources/theflags.png").convert("RGB")
assert strip.size == (166, 3295)
# Compare at equal sampling density after Retina rendering and downsampling.
strip = strip.resize((332,6590), Image.Resampling.BILINEAR).resize(strip.size)
rows = {}
for top in [*range(0, 104, 7), 103]:
    image = first if not top else screen(f"language-row-{top}")
    for i in range(7):
        row = top + i
        height = min(30, strip.height - row * 30)
        x, y = 408, 392 + 30*i
        # Avoid the green selection border only on the first row.
        pad = 5 if row == 0 else 0
        actual = image.crop((x+pad,y+pad,x+166-pad,y+height-pad))
        expected = strip.crop((pad,row*30+pad,166-pad,row*30+height-pad))
        for shift in (-1, 1, -30, 30):
            start = row*30 + pad + shift
            if 0 <= start <= strip.height - actual.height:
                alt = strip.crop((pad,start,166-pad,start+actual.height))
                assert error(actual, expected) < error(actual, alt), (row,shift)
        rows[row] = max(rows.get(row,0),error(actual, expected))
assert len(rows) == 110
print("Worst row",max(rows.items(),key=lambda item:item[1]),"last",rows[109])
assert max(rows.values()) < 6
