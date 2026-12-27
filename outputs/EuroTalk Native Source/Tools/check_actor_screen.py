"""Compare EUROTALK_ACTOR_AUDIT images to the Finnish disc and Windows layout."""
import io
import sys
from pathlib import Path
from PIL import Image, ImageChops, ImageCms, ImageStat

disc = Path(__file__).resolve().parents[2] / "EuroTalk Data/Disc/data"
folder = Path(sys.argv[1])


def compare(screen, source, x, y, mask=None):
    original = Image.open(source).convert("RGB")
    if mask is None:
        # White is the transparent key on the original portrait strips.
        mask = original.convert("L").point(lambda p: 255 if p < 240 else 0)
    actual = screen.crop((x, y, x + original.width, y + original.height))
    error = max(ImageStat.Stat(ImageChops.difference(actual, original), mask).mean)
    print(source.relative_to(disc), round(error, 2))
    if error > 12:
        raise SystemExit(f"Image mismatch at {x},{y}")


for selected in (1, 2):
    shot = Image.open(folder / f"actor-{selected}.png").convert("RGB")
    if "icc_profile" in shot.info:
        profile = ImageCms.ImageCmsProfile(io.BytesIO(shot.info["icc_profile"]))
        shot = ImageCms.profileToProfile(shot, profile, ImageCms.createProfile("sRGB"))
    shot = shot.resize((1024, 768))
    grid = disc / "interface/chooseact/2thumbs.png"
    background = Image.new("L", (896, 226), 255)
    for side, base, target in [("male", 181, 165), ("female", 652, 644)]:
        for index in (1, 2):
            assets = disc / ("video" + side[0]) / (side + str(index))
            x = base + (index - 1) * 109
            compare(shot, assets / "thumb.png", x, 475)
            background.paste(0, (x-63-10, 52, x-63+90, 169))
            if index == selected:
                compare(shot, assets / "actor.png", target, 101)
    compare(shot, grid, 63, 412, background)
