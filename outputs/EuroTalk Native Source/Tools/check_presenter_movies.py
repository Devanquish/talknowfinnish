"""Compare the two human presenters with the Windows video and cue files."""
import hashlib
import json
import subprocess
from pathlib import Path

from PIL import Image

root = Path(__file__).resolve().parents[1]
video = root / "Resources/video"
catalog = json.loads((video / "manifest.json").read_text())


def seconds(code):
    h, m, s, ticks = map(int, code.split(":"))
    return h * 3600 + m * 60 + s + ticks / 30


for key, name in (("m2", "Male"), ("f2", "Female")):
    folder = root.parent / "EuroTalk Data/Disc/data" / ("video" + key[0]) / (name.lower() + "2")
    movie = folder / (name + ".wmv")
    timing = folder / ("PC" + name + ".txt")
    entry = catalog[key]
    assert hashlib.sha256(movie.read_bytes()).hexdigest() == entry["sourceSHA256"]
    assert entry["fps"] == 25
    cues = {}
    for line in timing.read_text().splitlines():
        action, start, end = line.split("|")
        cues[action] = [seconds(start), seconds(end)]
        assert 0 <= seconds(start) < seconds(end) <= (entry["count"] + 1) / 25
    assert cues == entry["cues"]
    assert set(cues) == {"Idle", "Speak", "Yes", "No"}
    raw = subprocess.check_output(["ffmpeg", "-v", "error", "-i", str(movie),
                                   "-fps_mode", "passthrough", "-pix_fmt", "rgb24",
                                   "-f", "rawvideo", "-"])
    size = 240 * 284 * 3
    assert len(raw) == (entry["count"] + 1) * size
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
    print(name, entry["count"], "frames and four Windows cues verified")
