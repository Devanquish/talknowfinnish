"""Audit --study-pdf-test output with Poppler and Pillow, using the supplied disc."""
import argparse
import hashlib
import json
import subprocess
import tempfile
from collections import defaultdict
from pathlib import Path

from PIL import Image, ImageChops


def flat(image):
    rgba = image.convert("RGBA")
    return Image.alpha_composite(Image.new("RGBA", rgba.size, "white"), rgba).convert("RGB")


def extract(pdf, folder):
    prefix = folder / pdf.stem
    subprocess.run(["pdfimages", "-png", pdf, prefix], check=True)
    pages = defaultdict(list)
    for row in subprocess.check_output(["pdfimages", "-list", pdf], text=True).splitlines()[2:]:
        page, number, kind = row.split()[:3]
        images = pages[int(page)]
        with Image.open(folder / f"{pdf.stem}-{int(number):03}.png") as image:
            if kind == "smask":
                images[-1].putalpha(image.convert("L"))
            elif kind == "image":
                images.append(image.convert("RGBA"))
            else:
                raise ValueError(f"{pdf}: unexpected PDF image type {kind}")
    return pages


parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("folder", type=Path)
parser.add_argument("--disc", type=Path, required=True, help="Original Disc/data folder")
args = parser.parse_args()
resources = Path(__file__).resolve().parents[1] / "Resources"
catalog = json.loads((resources / "print.json").read_text())
count = 0
for topic, entry in catalog.items():
    pdf = args.folder / (topic + ".pdf")
    with tempfile.TemporaryDirectory() as temp:
        pages = extract(pdf, Path(temp))
    items = entry["items"]
    numbers = subprocess.check_output(["pdftotext", "-layout", pdf, "-"], text=True).split("\f")[:-1]
    expected = list(range(1, (len(items) + 9) // 10 + 1))
    if sorted(pages) != expected or [n.strip() for n in numbers] != list(map(str, expected)):
        raise ValueError(f"{topic}: missing or misnumbered page")
    for page in expected:
        rows = items[(page-1)*10:page*10]
        if len(pages[page]) != 4 + 4*len(rows):
            raise ValueError(f"{topic} page {page}: unexpected number of images")
        for slot, item in enumerate(rows):
            for offset, role in enumerate(("picture", "target", "source")):
                art = item[role]
                source = args.disc / art["source"]
                if hashlib.sha256(source.read_bytes()).hexdigest() != art["sourceSHA256"]:
                    raise ValueError(f"Disc mismatch: {source}")
                actual = flat(pages[page][5 + slot*4 + offset])
                with Image.open(resources / "assets" / art["file"]) as prepared:
                    reference = flat(prepared)
                if actual.size != reference.size or ImageChops.difference(actual, reference).getbbox():
                    raise ValueError(f"{topic} page {page} slot {slot}: {role} mismatch")
                count += 1
if count != 822:
    raise ValueError(f"Expected 822 assets, found {count}")
print("Verified 822 embedded images and labels, original disc hashes and page numbers.")
