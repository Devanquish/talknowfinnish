"""Compare --score-flip-test renders to both original Finnish score images."""
from pathlib import Path
import math
import sys
from PIL import Image, ImageChops, ImageStat

folder = Path(sys.argv[1])
disc = Path(__file__).resolve().parents[2] / "EuroTalk Data/Disc/data/interface/common/games"
faces = [Image.open(disc / f"score{side}.png").convert("RGBA") for side in ("front", "back")]


def flatten(image):
    background = Image.new("RGB", image.size, "white")
    background.paste(image, mask=image.getchannel("A"))
    return background


for tick in range(0, 1001, 125):
    with Image.open(folder / f"{tick}.png") as image:
        scale = image.width // 1024
        assert scale in (1, 2) and image.size == (1024*scale, 768*scale)
        width = 305 * tick // 1000
        signed = round(305 * tick / 1000 * math.cos(math.radians(360*tick/1000)))
        height = abs(signed)
        bounds = image.getbbox()
        if not height:
            assert bounds is None, tick
            continue
        x, y = (1024-width)//2, (768-height)//2
        assert bounds == tuple(v*scale for v in (x, y, x+width, y+height)), (tick, bounds)
        actual = flatten(image.crop(bounds).convert("RGBA"))
        errors = []
        for face in faces:
            difference = ImageChops.difference(actual, flatten(face.resize(actual.size)))
            errors.append(sum(ImageStat.Stat(difference).mean)/3)
        back = signed < 0
        assert errors[back] < errors[not back], (tick, errors)
        # Only the front has a native score and its drop shadow.
        if back:
            assert errors[1] < 6, (tick, errors)
        print(tick, "back" if back else "front", width, height, round(errors[back], 2))

# Independent check of aspect ratio against captured Windows Words Hard.
# Infer progress from width only. These stills have no time stamps.
def purple_size(path):
    with Image.open(path) as capture:
        area = capture.convert("RGB").crop((704+680, 378+430, 704+1370, 378+1100))
    points = [(x,y) for y in range(area.height) for x in range(area.width)
              for r,g,b in (area.getpixel((x,y)),) if b > 150 and b-r > 75 and b-g > 95]
    return tuple(max(axis)-min(axis)+1 for axis in zip(*points))


review = Path(__file__).resolve().parents[2] / "WindowsReview"
full_width, full_height = purple_size(review / "win-final3.png")
for n in (1, 2):
    width, height = purple_size(review / f"win-final{n}.png")
    t = width / full_width
    predicted = full_height*t*abs(math.cos(math.tau*t))
    print("Windows", n, width, height, "predicted height", round(predicted, 2))
    # Thresholding the antialiased edge can shift either bound.
    assert abs(height-predicted) <= 6
