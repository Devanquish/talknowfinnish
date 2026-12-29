"""Read shared header controls from EUROTALK_LESSON_CAPTURES using WindowsReview references."""
import csv
from pathlib import Path
import sys
from PIL import Image, ImageChops, ImageStat

folder = Path(sys.argv[1]).resolve()
topics = "Words Phrases Food Body Shopping Countries Colours Numbers Time".split()


def read_header(path, windows=False):
    with Image.open(path) as source:
        if windows:
            if source.size != (3456, 2168):
                raise ValueError(path)
            source = source.crop((704, 378, 2752, 1914))
        if source.width * 3 != source.height * 4:
            raise ValueError(path)
        # Keep the original scaling ratio, with padding below the header.
        header = source.crop((0, 0, source.width, source.height // 6)).convert("RGB").resize((1024, 128))
    red, green, _ = header.crop((915, 40, 975, 92)).split()
    ink = ImageChops.subtract(red, green).point(lambda v: 255 if v > 120 else 0)
    # The unlit 7 has darker lettering in Colours, Numbers and Time.
    # Average the interior instead of sampling one point on the glyph.
    lights = tuple(ImageStat.Stat(header.crop((48+32*i,54,64+32*i,70))).mean[0] < 180
                   for i in range(10))
    return ink, lights


def overlap(a, b):
    return ImageChops.darker(a,b).histogram()[255] / max(1, ImageChops.lighter(a,b).histogram()[255])


templates = {}
for q in range(1, 11):
    ink, lights = read_header(folder.parent / f"win-complete-{q}.png", True)
    if lights != tuple(i < q for i in range(10)):
        raise ValueError(f"Windows reference {q}")
    templates[5*(q-1)] = ink, lights

failures = []
with (folder / "lesson-hud.csv").open("w", newline="") as out:
    report = csv.writer(out)
    report.writerow(["capture","expected","read","overlap","active_lights"])
    for topic in topics:
        for mode in ("Easy", "Hard"):
            key = f"{topic}-{mode}"
            if topic == "Words":
                key = "first-real" if mode == "Easy" else "hard-real"
            start, first = read_header(folder.parent / f"win-{key}.png", True)
            if first != templates[0][1] or overlap(start, templates[0][0]) < .75:
                raise ValueError(f"Different Windows header for {key}")
            for q in range(1, 11):
                path = folder / f"{topic}-{mode}-{q}.png"
                ink, lights = read_header(path)
                expected = 5*(q-1)
                ranked = sorted(((overlap(ink, ref), n) for n,(ref,_) in templates.items()), reverse=True)
                best, score = ranked[0]
                report.writerow([path.name, expected, score, round(best,4), sum(lights)])
                if score != expected or best < .75 or best == ranked[1][0] or lights != templates[expected][1]:
                    failures.append(path.name)
if failures:
    raise SystemExit(f"Review {len(failures)} headers: {failures}")
print("180 lesson scores and 1800 progress lights matched the shared Windows header templates.")
