"""Check recovered Delphi handlers and compile the native draws with fixed tickets."""
from pathlib import Path
import configparser
import hashlib
import re
import subprocess
import tempfile

root = Path(__file__).resolve().parents[1]
windows = root.parent / 'EuroTalk Source Recovery/Windows'
exe = (windows / 'TalkNow.exe').read_bytes()
config = configparser.ConfigParser()
config.read(root.parent / 'EuroTalk Data/Disc/Config.txt')
initial, gain, ceiling, loss, floor = map(int, config['Defaults']['Weights'].split(','))

def require(ok, message):
    if not ok:
        raise SystemExit(message)

# Bind the reference arithmetic below to the reviewed code in this edition.
for start, end, digest in [
    (0x5491f8, 0x549384, 'dd22a1907382d33e9cb2be92532b8808c71e592d5e254d1fe40eae87ead8715e'),
    (0x549384, 0x54940c, '1c2043a3e7d242ccf6195ddcbd1e0ff7f64a89416156fdb080eff6fcf410c570')
]:
    require(hashlib.sha256(exe[start-0x400c00:end-0x400c00]).hexdigest() == digest,
            f'Review updated Windows routine {start:x}')

handlers = {}
for path in (windows / 'pseudocode').glob('00*_TForm_*__EtStateList1*Entry.c'):
    body = path.read_text()
    call = re.search(r'FUN_005493(84|c8)\((.*?)\);', body, re.S)
    if not call:
        continue
    form = path.name.split('TForm_')[1].split('__')[0]
    flag = re.findall(r'param_1 \+ (0x\w+)\) == ', body[:call.start()])
    require(flag and f"param_1 + {flag[-1]}) = 1;" in body[call.end():], path)
    args = re.sub(r'iVar\d+', 'index', ''.join(call[2].split()))
    if "param_1[" in args:
        require("int *param_1" in body, path)
        args = re.sub(r"param_1\[(0x\w+)\]", lambda m: f"*(undefined4*)(param_1+{int(m[1],16)*4:#x})", args)
    handlers.setdefault(form, {})[call[1]] = (flag[-1], args)
require(len(handlers) == 16, handlers.keys())
for form, calls in handlers.items():
    require(calls.get('84') == calls.get('c8') and len(calls) == 2, (form, calls))
print('32 Windows answer handlers share target and first-attempt flag within each pair', flush=True)

swift = '\n'.join(p.read_text() for p in (root/'Sources').glob('*.swift') if 'Checks' not in p.name)
draws = dict(re.findall(r'func weighted(\w+)\(_ candidates: \[Int\]\) -> Int \{(.*?)\n    \}', swift, re.S))
fields = dict(Food='weights', Body='bodyWeights', Shopping='shoppingWeights', Word='wordsWeights',
              Country='countriesWeights', Colour='coloursWeights', Number='numberWeights', Time='timeWeights')
require(draws.keys() == fields.keys(), draws.keys())
draws['Phrase'] = draws['Word']
fields['Phrase'] = 'phraseWeights'
hard = re.search(r'var draw = lessonRandom[.]draw\(in: [^\n]+hardWeight.*?(?=gameAsked.insert)', swift, re.S)
require(hard, 'Review hard draw')
hard_body = hard[0]
hard_weight = re.search(r'func hardWeight\(.*?\n    \}', swift, re.S)[0]
for section in ('Food','Body','Shopping'):
    draws[section+'Hard'] = 'var gameAnswer = 0\n'+hard_weight+'\n'+hard_body+'\nreturn gameAnswer'
    fields[section+'Hard'] = fields[section]
quiz = re.search(r'func quizWeightedIndex\(.*?\n    \}', swift, re.S)[0]
expressions = re.findall(r'correct \? max\(1, *\w+ *\* *71 */ *100\) *: *min\(800, *\w+ *\* *2\)', swift)
require(len(expressions) == 15, f'Review {len(expressions)} answer expressions')
code = [quiz, 'var checks = 0']
for i, expr in enumerate(expressions):
    expr = re.sub(r"\bw\b", "weight", expr)
    code.append(f'''
for weight in {floor}...{ceiling} {{
    for correct in [false,true] {{
        let actual = {expr}
        let expected = correct ? max({floor},weight*(100-{loss})/100) : min({ceiling},weight*(100+{gain})/100)
        precondition(actual == expected,"weight expression {i}")
        checks += 1
    }}
}}''')
code.append('print("Weight updates",checks)\nchecks = 0')
for name, body in draws.items():
    section = 'Phrases' if name == 'Phrase' else name.removesuffix('Hard')
    code.append(f'func draw{name}(_ candidates:[Int], _ ticketValue:Int, _ values:[Int:Int], _ total:Int) -> Int {{')
    if 'section' in body:
        code.append(f'let section = "{section}"')
    for field in sorted(set(fields.values())):
        if re.search(r'\b'+field+r'\b',body) and not (field == 'weights' and 'let weights =' in body):
            code.append(f'let {field} = '+('values' if field == fields[name] else '[Int:Int]()'))
    code.append('func fixed(in range:Range<Int>) -> Int { precondition(range == 0..<total); return ticketValue }')
    code.append(body.replace('lessonRandom.draw(', 'fixed(')+'\n}')
code.append(f'''
let ids = [8,2,7,1]
for values in [[8:{floor},2:{ceiling},1:71],[8:{ceiling},7:1,1:2],[:]] as [[Int:Int]] {{
    let weights = ids.map {{values[$0] ?? {initial}}}
    let total = weights.reduce(0,+)
    var ticket = 0
    for (index,weight) in weights.enumerated() {{
        for _ in 0..<weight {{
            precondition(quizWeightedIndex(weights,ticket:ticket) == index)
            checks += 1
''')
for name in draws:
    code.append(f'precondition(draw{name}(ids,ticket,values,total) == ids[index],"{name}"); checks += 1')
code.append('ticket += 1\n} } }\nprint("Draw decisions",checks)')
with tempfile.TemporaryDirectory() as tmp:
    source = Path(tmp)/'main.swift'
    source.write_text('\n'.join(code))
    subprocess.run(['xcrun','swift',source],check=True)
