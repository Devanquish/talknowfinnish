"""Prepare the original Records -> TypeName instruction artwork."""
from pathlib import Path
import hashlib
import json
from PIL import Image


def prepare_name_entry(root, data):
    relative = "sources/7source/general/newstur.png"
    candidates = {str(p.relative_to(data)).lower(): p for p in data.rglob("*") if p.is_file()}
    source = candidates[relative]
    image = Image.open(source).convert("RGBA")
    key = image.getpixel((0, image.height-1))[:3]
    image.putdata([(r,g,b,0 if (r,g,b) == key else a) for r,g,b,a in image.getdata()])
    name = hashlib.sha256((relative+"|True").encode()).hexdigest()[:20]+".png"
    (root/"Resources/assets").mkdir(parents=True, exist_ok=True)
    image.save(root/"Resources/assets"/name)
    descriptor = {"records": {"source": relative, "file": name, "width": image.width,
                              "height": image.height, "sourceSHA256": hashlib.sha256(source.read_bytes()).hexdigest()}}
    (root/"Resources/name-entry.json").write_text(json.dumps(descriptor, indent=2))


if __name__ == "__main__":
    root = Path(__file__).resolve().parents[1]
    prepare_name_entry(root, root.parents[1]/"outputs/EuroTalk Data/Disc/data")
