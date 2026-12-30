"""Cross-check lesson selection with the recovered Win32 Random and pool sizes."""
from pathlib import Path
import re
import subprocess
import tempfile

root = Path(__file__).resolve().parents[1]
windows = root.parent / 'EuroTalk Source Recovery/Windows'
exe = (windows / 'TalkNow.exe').read_bytes()
offset = 0x4032c0 - 0x400c00
routine = exe[offset:offset+26]
if routine.hex() != '5331db699308b054000584080842899308b05400f7e289d05bc3':
    raise ValueError(routine.hex())
effect_offset = 0x4de8fc - 0x400c00
effect_code = exe[effect_offset:effect_offset+24]
if effect_code.hex() != '89c06915b06a550005840808428915b06a5500f7e289d0c3':
    raise ValueError(effect_code.hex())
factor = int.from_bytes(routine[9:13], 'little')
forms = {}
for path in sorted((windows/'pseudocode').glob('*__EtStateList1StartQuestionEntry.c')):
    body = path.read_text()
    form = path.name.split('TForm_')[1].split('__')[0]
    slots = re.search(r'FUN_004032c0\((\d+)\)', body)
    if not slots or form.startswith('Words'):
        continue
    limits = re.findall(r'FUN_00404c6c\("(\d+)"\s*,1,(0x\w+),',body)
    if len(limits) != 2 or limits[0] != limits[1] or body.index('FUN_004032c0') > body.index('FUN_005491f8'):
        raise ValueError(form)
    digits, length = limits[0]
    pool = [int(digits[i:i+2]) for i in range(0,int(length,16),2)]
    swift = (root/'Sources'/f'{form}.swift').read_text()
    if f'lessonRandom.choices(pool:Array(1...{len(pool)})' not in swift or pool != list(range(1,len(pool)+1)):
        raise ValueError(form)
    forms[form] = (len(pool),int(slots[1]))
if len(forms) != 9:
    raise ValueError(forms)
print(forms)
# Also cover both shared Words/Phrases forms, including the language 92 filter.
cases = list(forms.values()) + [(n,k) for n in (30,37,39) for k in (4,10)]
expected = []
def draw(n):
    global seed
    seed = (seed*factor + 1) % (1 << 32)
    return (seed*n) // (1 << 32)

for initial in (0,1,123456789,2**32-1):
    seed = initial
    for _ in range(20):
        for size,count in cases:
            slot = draw(count)
            target = 1 + draw(size*100)//100
            pool = [i for i in range(1,size+1) if i != target]
            cards = [target if i == slot else pool.pop(draw(len(pool))) for i in range(count)]
            positions = list(range(count))
            order = [positions.pop(draw(len(positions))) for i in range(count)]
            expected.append(f'{seed} {cards} {order}')
with tempfile.TemporaryDirectory() as temp:
    main = Path(temp)/'main.swift'
    main.write_text('''
import Foundation
let effect = LessonRandom.effects(at:Date(timeIntervalSince1970:86401.25))
precondition(effect.state == 1250)
let independent = LessonRandom.questions(counter:0x10000003f)
precondition(independent.state == 63)
for _ in 0..<100 {
    _ = effect.draw(in:1..<5)
    _ = effect.draw(in:0..<2500)
    _ = effect.draw(in: -5..<5)
}
precondition(independent.state == 63)
let prior = effect.state
_ = independent.draw(in:0..<100)
precondition(effect.state == prior)
for seed:UInt32 in [0,1,123456789,.max] {
    let rng = LessonRandom(seed:seed)
    for _ in 0..<20 {
        for (size,count) in ''' + str(cases) + ''' {
            let slot = rng.draw(in:0..<count)
            let target = rng.draw(in:0..<(size*100))/100+1
            let cards = rng.choices(pool:Array(1...size),answer:target,slot:slot,count:count)
            let order = rng.permutation(Array(0..<count))
            print(rng.state,cards,order)
        }
    }
}
''')
    binary = Path(temp)/'draws'
    subprocess.run(['xcrun','swiftc',root/'Sources/LessonRandom.swift',main,'-o',binary],check=True)
    actual = subprocess.check_output([binary],text=True).splitlines()
    if actual != expected:
        raise ValueError('Lesson draw sequence mismatch')
print(len(actual),'seeded choice and permutation cases passed')
