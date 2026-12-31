"""Verify every bundled RGB frame against the original disc bitstreams."""
import hashlib
import json
from pathlib import Path
import subprocess
import sys
from PIL import Image

resources = Path(sys.argv[1])
for movie, path, count, rate in (
    ('frank', 'body/easy/frank.avi', 91, 15),
    ('globe', 'countries/practice/globe.mpg', 144, 30),
):
    folder = resources / 'video' / movie
    source = resources / 'Original Disc Data/data/interface' / path
    manifest = json.loads((folder / 'manifest.json').read_text())
    assert manifest['sourceSHA256'] == hashlib.sha256(source.read_bytes()).hexdigest()
    assert manifest['fps'] == rate and manifest['count'] == count
    assert len(list(folder.glob('*.png'))) == count
    frames = subprocess.check_output(['ffmpeg', '-v', 'error', '-nostdin', '-i', str(source),
                                      '-an', '-fps_mode', 'passthrough', '-pix_fmt', 'rgb24',
                                      '-f', 'rawvideo', '-'])
    size, remainder = divmod(len(frames), count)
    assert not remainder and size
    for i in range(count):
        with Image.open(folder / f'{i:04d}.png') as frame:
            if frame.convert('RGB').tobytes() != frames[i*size:(i+1)*size]:
                raise ValueError((movie, i))
    print(movie, count, 'RGB frames matched at', rate, 'fps')
