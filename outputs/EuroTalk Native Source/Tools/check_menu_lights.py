"""Compare a --quiz-learning-test lamp screenshot against the Windows form and disc."""
import io
import json
import sys
from pathlib import Path

from PIL import Image, ImageCms

out = Path(__file__).resolve().parents[2]
form = json.loads((out / 'EuroTalk Source Recovery/Windows/forms/TFORM_MENU.json').read_text())
strip = Image.open(out / 'EuroTalk Data/Disc/data/interface/mainmenu/lights.png').convert('RGB')
shot = Image.open(sys.argv[1]).convert('RGB')
if 'icc_profile' in shot.info:
    profile = ImageCms.ImageCmsProfile(io.BytesIO(shot.info['icc_profile']))
    shot = ImageCms.profileToProfile(shot, profile, ImageCms.createProfile('sRGB'))
shot = shot.resize((1024, 768))


def nodes(parent):
    yield parent
    for child in parent['children']:
        yield from nodes(child)


def distance(a, b):
    return sum((x-y)**2 for x, y in zip(a, b))


lights = {node['name']: node['properties'] for node in nodes(form)
          if node['name'].startswith('DIBIS_Light')}
palette = [strip.getpixel((12*i+6, 6)) for i in range(5)]
errors = []
for number in range(1, 46):
    light = lights[f'DIBIS_Light{number}']
    expected = light.get('ImageIndexX', 0)
    pixel = shot.getpixel((light['Left']+6, light['Top']+6))
    distances = [distance(pixel, color) for color in palette]
    # Retina resampling and display color conversion can shift center pixels.
    if distances.index(min(distances)) != expected or distances[expected] > 25**2:
        errors.append(f'Lamp {number}: {pixel}, expected near {palette[expected]}')
if errors:
    raise SystemExit('\n'.join(errors))
print('All 45 rendered lamp colors match Windows frame assignments.')
