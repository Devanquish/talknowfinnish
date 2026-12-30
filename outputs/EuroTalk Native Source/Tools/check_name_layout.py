"""Compare --name-entry-test output to the archived Windows login screens."""
import sys
from pathlib import Path
from PIL import Image, ImageChops, ImageStat

windows = Path(__file__).resolve().parents[2] / "WindowsReview"
native = Path(sys.argv[1])


def error(image):
    return sum(ImageStat.Stat(image).mean) / 3


for ref, sample, variable in [
    ("ru-name", "type-name", (359, 469, 665, 501)),
    ("after-name", "new-user", (360, 512, 665, 552)),
    ("return2", "single-learner-down", (398, 143, 586, 161)),
]:
    with Image.open(windows / f"win-{ref}.png") as original:
        assert original.size == (3456, 2168)
        target = original.convert("RGB").crop((704, 378, 2752, 1914)).resize((1024, 768))
    with Image.open(native / f"{sample}.png") as snapshot:
        diff = ImageChops.difference(target, snapshot.convert("RGB").resize(target.size))
    # Learner names differ between fixtures. Keep the surrounding controls.
    diff.paste((0, 0, 0), variable)
    worst = max((error(diff.crop((x, y, x+32, y+32))), x, y)
                for y in range(0, 768, 32) for x in range(0, 1024, 32))
    print(sample, "mean", round(error(diff), 3), "worst tile", worst)
    if ref != "after-name":
        arrow = error(diff.crop((762, 449, 829, 516)))
        print("arrow", round(arrow, 3))
        assert arrow < 3, sample
    assert error(diff) < 1 and worst[0] < 9, sample

# The Windows modal has its own screen origin, independent of the course canvas.
with Image.open(windows / "win-post-help.png") as original:
    assert original.size == (3456, 2168)
    dialog = original.convert("RGB").crop((568, 670, 1478, 1432))
with Image.open(native / "intro-help.png") as snapshot:
    assert snapshot.size in ((455, 381), (910, 762))
    delta = ImageChops.difference(dialog, snapshot.convert("RGB").resize(dialog.size))
for part, rect, maximum in [
    ("dialog", (0, 0, 455, 381), 3),
    ("page 35", (61, 71, 395, 322), 3),
    ("exit", (205, 326, 253, 376), 6),
]:
    value = error(delta.crop(tuple(2 * v for v in rect)))
    print(part, "mean", round(value, 3))
    assert value < maximum, part
