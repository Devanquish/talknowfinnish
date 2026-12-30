"""Cross-check --number-rounds-test captures against disc numerals and Windows table."""
from pathlib import Path
import json
import sys
from PIL import Image, ImageChops, ImageStat

folder = Path(sys.argv[1]).resolve()
disc = Path(__file__).resolve().parents[2]/"EuroTalk Data/Disc/data/interface/numbers/easy/table"
digits = {i:Image.open(disc/f"{i}.png").convert("RGB") for i in range(1,21)}


def distance(a,b):
    return sum(ImageStat.Stat(ImageChops.difference(a,b)).mean)/3


for mode in ("Easy","Hard"):
    ref = folder.parent/f"win-Numbers-{mode}.png"
    if not ref.is_file():
        ref = Path(__file__).resolve().parents[2]/"WindowsReview"/ref.name
    with Image.open(ref) as source:
        reference = source.crop((704,378,2752,1914)).convert("RGB").resize((1024,768))
    errors = []
    for q in range(1,11):
        path = folder/f"{mode}-{q}.png"
        cells = json.loads(path.with_suffix(".json").read_text())
        answer, = cells.pop()
        with Image.open(path) as source:
            frame = source.convert("RGB").resize((1024,768))
        read = []
        for expected,x,y,w,h in cells:
            patch = frame.crop((x,y,x+w,y+h))
            if mode == "Easy":
                matches = sorted((distance(patch, art),i) for i,art in digits.items())
                err, value = matches[0]
                if value != expected or err >= matches[1][0]:
                    raise ValueError((path,expected,matches[:2]))
            else:
                # PaintBox1..20 on the original trapezoidal board, in row order.
                rows = [([414,463,512,561],215,45,23), ([406,459,511,564],239,49,26),
                        ([398,455,512,569],268,53,33), ([387,450,512,575],302,58,40),
                        ([375,443,512,580],343,63,48)]
                board = [(left,top,width,height) for xs,top,width,height in rows for left in xs]
                value = board.index((x,y,w,h))+1
                if value != expected:
                    raise ValueError((path,expected,value))
                err = distance(patch,reference.crop((x,y,x+w,y+h)))
            if err > (15 if mode == "Easy" else 5):
                raise ValueError((path, expected, err))
            errors.append(err)
            read.append(value)
        if read.count(answer) != 1 or len(set(read)) != (4 if mode=="Easy" else 20):
            raise ValueError((path,read,answer))
    print(mode,len(errors),max(errors))

# FormCreate cycles chip1..5. IncScoreEntry 00523310 uses ten chips
# per heap, six pixels apart, with Left = heap.Left - (Random(10)-5).
# Read only the exposed rim so the next chip can overlap the artwork.
heaps = [(149,273),(207,274),(282,283),(166,345),(232,348)]
rims = [Image.open(disc.parent/'chips'/f'chip{i}.png').convert('RGB').crop((12,27,40,30))
        for i in range(1,6)]
observed = []
previous = {}
covered = 0
for round_number in range(1,11):
    with Image.open(folder/f'Easy-{round_number}.png') as source:
        frame = source.convert('RGB').resize((1024,768))
    score = 5*(round_number-1)
    for index in range(score):
        x,y = heaps[index//10]
        y -= 6*(index%10)
        # The fourth stack at y=345 reaches y=291 at 40 points.
        # Its top chip covers the lower rims of heap one. Test the
        # foreground there against chip 40 rather than a hidden design.
        if index < 2 and score >= 40:
            front = 39
            x,y = heaps[front//10]
            y -= 6*(front%10)
            sample_y = heaps[0][1] - index*6 + 27
            patch = frame.crop((x+12,sample_y,x+40,sample_y+3))
            with Image.open(disc.parent/'chips'/'chip5.png') as source:
                art = source.convert('RGB')
            delta = sample_y-y
            candidates = [(distance(patch,art.crop((12-j,delta,40-j,delta+3))),j)
                          for j in range(-4,6)]
            error,jitter = min(candidates)
            if error > 23:
                raise ValueError(('Overlapping heaps',round_number,index,error))
            covered += 1
            continue
        matches = []
        for jitter in range(-4,6):
            patch = frame.crop((x+jitter+12,y+27,x+jitter+40,y+30))
            matches.extend((distance(patch,art),design,jitter) for design,art in enumerate(rims))
        error,design,jitter = min(matches)
        if design != index%5 or error > 23:
            raise ValueError((round_number,index,sorted(matches)[:3]))
        if previous.setdefault(index,jitter) != jitter:
            raise ValueError(('Chip moved between questions',round_number,index))
        observed.append(error)
print('Visible chip rims',len(observed),'foreground checks',covered,'max error',max(observed))

# Compare the endpoints captured by checkSafeFinale, before the screen
# colour conversion and Retina resampling used for normal screenshots.
strip = Image.open(disc.parent/'safe.png').convert('RGB')
background = Image.open(disc.parent/'numberseasybg.png').convert('RGB')
area = (145,219,339,380)
for index in range(7):
    with Image.open(folder/f'Safe-{index}.png') as source:
        frame = source.convert('RGB')
    sprite = strip.crop((0,index*164,248,(index+1)*164))
    if ImageChops.difference(frame.crop((434,217,682,381)),sprite).getbbox():
        raise ValueError(('Incorrect safe image',index))
    if index == 0:
        stacks = frame.crop(area)
    if index == 6:
        if ImageChops.difference(frame.crop(area),background.crop(area)).getbbox():
            raise ValueError('Chips still visible after safe closes')
        continue
    if ImageChops.difference(frame.crop(area),stacks).getbbox():
        raise ValueError(('Chip stacks changed before safe closed',index))
    for heap,(x,y) in enumerate(heaps):
        # The tenth chip is fully exposed at the top of each stack.
        art = Image.open(disc.parent/'chips'/'chip5.png').convert('RGB')
        top = y-9*6
        if not any(frame.crop((x+j+10,top+9,x+j+42,top+22)).tobytes() ==
                   art.crop((10,9,42,22)).tobytes() for j in range(-4,6)):
            raise ValueError(('Top chip not visible',heap,index))
print('All seven safe images match exactly, five complete heaps clear on frame six')

# NextEntry 00523410 hides all four number tiles before Safe1. The
# reveal and dismissal must therefore blend directly with the empty table.
for phase,first,last in [(1,None,0),(3,5,6),(4,6,None)]:
    progress = float((folder/f'Blend-{phase}.txt').read_text())
    actual = Image.open(folder/f'Blend-{phase}.png').convert('RGB')
    def endpoint(index):
        return background if index is None else Image.open(folder/f'Safe-{index}.png').convert('RGB')
    a,b = endpoint(first),endpoint(last)
    boxes = [(420,217,682,381)]
    if phase == 3:
        boxes.append(area)
    for box in boxes:
        channels = zip(a.crop(box).tobytes(),b.crop(box).tobytes(),actual.crop(box).tobytes())
        errors = [abs(round(x+(y-x)*progress)-z) for x,y,z in channels]
        print('Blend',phase,box,round(progress,3),'max channel difference',max(errors),
              'channels outside tolerance',sum(e>2 for e in errors))
        if max(errors) > 2:
            raise ValueError(('Unexpected intermediate pixels',phase,box))
