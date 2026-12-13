#!/usr/bin/env python3
"""Check all medal columns in the three --language-test Records page captures."""
import argparse
from pathlib import Path
from PIL import Image

parser = argparse.ArgumentParser()
parser.add_argument("folder", type=Path)
folder = parser.parse_args().folder
thresholds = (899, 900, 1199, 1200, 1499, 1500)
checked = 0
for page, part in enumerate(("first", "last", "empty")):
    image = Image.open(folder / f"english-records-{part}.png").convert("RGB")
    scale = image.width / 1097
    offset = (image.height - 1474 * scale) / 2
    for row in range(28):
        index = page * 28 + row
        score = thresholds[index % len(thresholds)] if index < 29 else 0
        for x, threshold in ((865, 900), (900, 1200), (934, 1500)):
            cx = int((x + 16) * scale)
            cy = int(offset + (329 + 36 * row) * scale)
            r = int(10 * scale)
            # Sample inside each 32x32 medal, away from adjacent columns.
            ink = sum(min(image.getpixel((u, v))) < 220
                      for u in range(cx-r, cx+r) for v in range(cy-r, cy+r))
            if (ink > 3) != (score >= threshold):
                raise SystemExit(f"{part} row {row+1} score {score} medal {threshold} mismatch")
            checked += 1
print(f"{checked} print medal positions verified")
