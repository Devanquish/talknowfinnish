from pathlib import Path
import re,json,hashlib,struct
p=Path('/Volumes/Talk Now! 1/Talk Now!.app/Contents/Resources/main.sc45'); b=p.read_bytes();out=Path('work/source-recovery/scripts');out.mkdir(exist_ok=True)
found=[]; hashes={}
# Scripts are stored as big-endian length-prefixed MacRoman text. Do not alter source.
for m in re.finditer(rb'(?=[\r\n\t ]*(?:on |function |--|global |local ))',b):
 start=m.start()
 if start<4:continue
 n=struct.unpack_from('>I',b,start-4)[0]
 if not 15<=n<=500000 or start+n>len(b):continue
 raw=b[start:start+n].split(b"\x00",1)[0]
 if any(c<32 and c not in (9,10,13) for c in raw):continue
 text=raw.decode('mac_roman').replace('\r','\n')
 handlers=re.findall(r'(?im)^(?:on|function)\s+(\w+)',text)
 if not handlers or not re.search(r'(?im)^end\s+\w+',text):continue
 sha=hashlib.sha256(raw).hexdigest(); name=f'{start:08x}_{handlers[0]}.supertalk'
 if sha not in hashes:
  (out/name).write_text(text);hashes[sha]=name
 found.append(dict(offset=start,length=n,sha256=sha,file=hashes[sha],handlers=handlers))
report=dict(source=str(p),source_sha256=hashlib.sha256(b).hexdigest(),records=len(found),unique_scripts=len(hashes),scripts=found)
Path('work/source-recovery/index.json').write_text(json.dumps(report,ensure_ascii=False,indent=2))
print('records',len(found),'unique',len(hashes),'total bytes',sum(x['length'] for x in found))
print('largest', sorted([(x['length'],x['file']) for x in found],reverse=True)[:12])
