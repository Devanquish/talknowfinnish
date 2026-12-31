"""Check rendered Award viewport against TFORM_AWARD and 00524df4."""
from pathlib import Path
import sys
from PIL import Image

folder = Path(sys.argv[1])
for rank in range(15):
    with Image.open(folder / f'award-row-{rank}.png') as screenshot:
        scene = screenshot.convert('RGB').resize((1024, 768))
    for row in range(10):
        y = 546 + row*18
        selected = row == min(rank,9)
        for label, x, width in [('score',138,40), ('name',198,233)]:
            region = scene.crop((x,y,x+width,y+18))
            red = black = 0
            for r,g,b in zip(*[iter(region.tobytes())]*3):
                red += r > 165 and g < 110 and b < 110
                black += max(r,g,b) < 110
            ink, unexpected = (red, black) if selected else (black, red)
            if ink < 10 or unexpected:
                raise ValueError((rank,row,label,red,black))
print('15 tied ranks, 150 visible rows and 300 score/name colours passed')
