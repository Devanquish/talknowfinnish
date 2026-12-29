"""Read four clock faces per question directly from rendered Time captures."""
from collections import Counter
from pathlib import Path
import sys
import json
import struct
from PIL import Image, ImageChops

folder = Path(sys.argv[1]).resolve()
root = Path(__file__).resolve().parents[2]
exe = (root/'EuroTalk Source Recovery/Windows/TalkNow.exe').read_bytes()
frames = struct.unpack_from('<36I', exe, 1370024)
if sorted(frames) != list(range(36)):
    raise ValueError("Unexpected Windows time table")
paired = (folder/'Easy-1.json').exists()
for mode, positions in [('Easy',[(78,513),(243,512),(411,514),(586,510)]),
                        ('Hard',[(176,165),(358,204),(546,202),(712,179)])]:
    strip = Image.open(root/f'EuroTalk Data/Disc/data/interface/time/{mode.lower()}/clockhandstrip.png').convert('RGB')
    masks = [strip.crop((106*i,0,106*(i+1),111)).getchannel('G').point(lambda g:255 if g<128 else 0)
             for i in range(36)]
    for windows in (True,False):
        shifts, readings = Counter(), []
        for q in range(1,2 if windows else 11):
            path = folder.parent/f'win-Time-{mode}.png' if windows else folder/f'Time-{mode}-{q}.png'
            if paired and not windows:
                path = folder/f'{mode}-{q}.png'
            with Image.open(path) as capture:
                if windows:
                    capture = capture.crop((704,378,2752,1914))
                frame = capture.convert('RGB').resize((1024,768)).getchannel('G')
            choices = []
            for x,y in positions:
                def match(mask,dx,dy):
                    patch = frame.crop((x+dx,y+dy,x+106+dx,y+111+dy))
                    hist = patch.histogram(mask)
                    return sum(i*n for i,n in enumerate(hist))/sum(hist)
                scores = sorted((match(mask,0,0),i) for i,mask in enumerate(masks))
                error,index = scores[0]
                choices.append(index)
                best = min((match(masks[index],i,j),i,j) for i in range(-2,3) for j in range(-2,3))
                shifts[best[1:]] += 1
                readings.append((error,scores[1][0]-error))
            if len(set(choices)) != 4 or (mode=='Easy' and any(i%3 for i in choices)):
                raise ValueError((path, choices))
            if paired and not windows:
                expected = json.loads(path.with_suffix('.json').read_text())
                ids = [frames.index(index)+1 for index in choices]
                if ids != expected[:4] or ids.count(expected[4]) != 1:
                    raise ValueError((path, ids, expected))
        if set(shifts) != {(0,0)} or any(error > 45 or gap < 3 for error,gap in readings):
            raise ValueError((mode, shifts, readings))
        print(mode, "Windows" if windows else "Mac",len(readings),"clock faces aligned")
