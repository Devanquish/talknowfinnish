"""Decode the two non-presenter movies without dropping or duplicating frames."""
import hashlib
import json
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory


def seconds(value):
    h, m, s, frame = map(int, value.split(':'))
    return h * 3600 + m * 60 + s + frame / 30


def prepare(data, out):
    for name, source, fps, count in [
        ('frank', data / 'interface/body/easy/frank.avi', 15, 91),
        ('globe', data / 'interface/countries/practice/globe.mpg', 30, 144),
    ]:
        dest = out / name
        dest.mkdir(parents=True, exist_ok=True)
        manifest = dict(fps=fps, count=count, sourceSHA256=hashlib.sha256(source.read_bytes()).hexdigest())
        if name == 'globe':
            cues = {}
            for line in source.with_suffix('.txt').read_text().splitlines():
                key, start, end = line.split('|')
                cues[key.lower()] = [seconds(start), seconds(end)]
            manifest['cues'] = cues
        with TemporaryDirectory(dir=dest) as tmp:
            subprocess.run(['ffmpeg', '-v', 'error', '-nostdin', '-i', str(source),
                            '-an', '-fps_mode', 'passthrough', '-start_number', '0',
                            str(Path(tmp) / '%04d.png')], check=True)
            frames = sorted(Path(tmp).glob('*.png'))
            if [f.name for f in frames] != [f'{i:04d}.png' for i in range(count)]:
                raise ValueError(f'Unexpected frame sequence in {source}')
            for frame in frames:
                frame.replace(dest / frame.name)
            for stale in dest.glob('[0-9][0-9][0-9][0-9].png'):
                if int(stale.stem) >= count:
                    stale.unlink()
            (dest / 'manifest.json').write_text(json.dumps(manifest))


if __name__ == '__main__':
    root = Path(__file__).resolve().parents[1]
    prepare(root.parent / 'EuroTalk Data/Disc/data', root / 'Resources/video')
