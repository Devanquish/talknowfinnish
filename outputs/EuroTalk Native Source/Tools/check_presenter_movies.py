"""Compare all four presenters with the Windows video and cue files."""
import sys
import hashlib
import json
import subprocess
from pathlib import Path

from PIL import Image

root = Path(__file__).resolve().parents[1]
resources = Path(sys.argv[1]) if len(sys.argv)>1 else root / "Resources"
video = resources / "video"
disc = resources / "Original Disc Data/data" if len(sys.argv)>1 else root.parent / "EuroTalk Data/Disc/data"
catalog = json.loads((video / "manifest.json").read_text())


def seconds(code):
    h, m, s, ticks = map(int, code.split(":"))
    return h * 3600 + m * 60 + s + ticks / 30


for key, name in (("m1", "Male"), ("f1", "Female"), ("m2", "Male"), ("f2", "Female")):
    human = key.endswith("2")
    folder = disc / ("video" + key[0]) / (name.lower() + key[1])
    movie = folder / (name + ".wmv" if human else name.lower() + ".avi")
    timing = folder / (("PC" if human else "") + name + ".txt")
    entry = catalog[key]
    assert hashlib.sha256(movie.read_bytes()).hexdigest() == entry["sourceSHA256"]
    assert entry["fps"] == (25 if human else 15)
    assert len(list((video / key).glob("*.png"))) == entry["count"]
    cues = {}
    for line in timing.read_text().splitlines():
        action, start, end = line.split("|")
        cues[action] = [seconds(start), seconds(end)]
        assert 0 <= seconds(start) < seconds(end) <= (entry["count"] + int(human)) / entry["fps"] + 1e-8
    assert cues == entry["cues"]
    assert set(cues) == {"Idle", "Speak", "Yes", "No"}
    rate = ["-fps_mode", "passthrough"]
    raw = subprocess.check_output(["ffmpeg", "-v", "error", "-i", str(movie),
                                   *rate, "-pix_fmt", "rgb24",
                                   "-f", "rawvideo", "-"])
    size = 240 * 284 * 3
    assert len(raw) == (entry["count"] + int(human)) * size
    if human:
        assert max(raw[-size:]) < 10
    for i in range(entry["count"]):
        path = video / key / f"{i:04d}.png"
        with Image.open(path) as frame:
            assert frame.convert("RGB").tobytes() == raw[i*size:(i+1)*size], path
            alpha = frame.getchannel("A")
            assert alpha.getextrema() == (0, 255), path
            assert not alpha.crop((0, 0, 40, 100)).getbbox(), path
            assert not alpha.crop((180, 0, 240, 100)).getbbox(), path
            if key == "m2":
                assert alpha.crop((76, 120, 125, 138)).getextrema() == (255, 255), path
    print(key, entry["count"], "frames and four Windows cues verified")
