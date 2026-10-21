from pathlib import Path
import json,re,struct,hashlib,shutil
root=Path('outputs/EuroTalk Source Recovery');out=root/'Mac';out.mkdir(parents=True,exist_ok=True)
old=json.loads(Path('work/source-recovery/index.json').read_text());b=Path(old['source']).read_bytes();(out/'main.sc45').write_bytes(b)
records=[];unique={}
for r in old['scripts']:
 raw=b[r['offset']:r['offset']+r['length']].split(b'\0',1)[0]
 if r['length']-len(raw) not in (23,24):continue
 sha=hashlib.sha256(raw).hexdigest()
 if sha not in unique:
  name=f"{r['offset']:08x}_{r['handlers'][0]}";unique[sha]=name
  for sub,ext,data in [('raw','.bin',raw),('scripts','.supertalk',raw.decode('mac_roman').replace('\r','\n').encode())]:
   (out/sub).mkdir(exist_ok=True);(out/sub/(name+ext)).write_bytes(data)
 records.append(dict(offset=r['offset'],length=len(raw),sha256=sha,file=unique[sha]+'.supertalk',handlers=r['handlers']))
report=dict(source_sha256=hashlib.sha256(b).hexdigest(),records=len(records),unique_scripts=len(unique),verified_byte_ranges=True,completeness='NOT established; extracted text records, not a full SC45 object parser',scripts=records)
(out/'index.json').write_text(json.dumps(report,ensure_ascii=False,indent=2))
print('Mac records',len(records),'unique',len(unique))
# Associate Delphi RTTI method tables with class names when pointer structure agrees.
import pefile
p=root/'Windows';data=(p/'TalkNow.exe').read_bytes();pe=pefile.PE(data=data);index=json.loads((p/'index.json').read_text());base=pe.OPTIONAL_HEADER.ImageBase
byoff={m['tableOffset']:m for m in index['methods']};tables=[]
for start in sorted(byoff):
 if any(t['start']<=start<t['end'] for t in tables):continue
 count=struct.unpack_from('<H',data,start-2)[0]
 if not 1<=count<=1000:continue
 entries=[];off=start
 for _ in range(count):
  if off not in byoff:break
  entries.append(byoff[off]);off+=struct.unpack_from('<H',data,off)[0]
 if len(entries)!=count:continue
 ptr=base+pe.get_rva_from_offset(start-2);classes=[]
 for m in re.finditer(re.escape(struct.pack('<I',ptr)),data):
  try:
   cptr=struct.unpack_from('<I',data,m.start()+8)[0];coff=pe.get_offset_from_rva(cptr-base);n=data[coff];name=data[coff+1:coff+1+n].decode('ascii')
   if re.fullmatch(r'T\w{1,100}',name):classes.append(name)
  except Exception:pass
 tables.append(dict(start=start,end=off,classes=classes,methods=entries))
 for e in entries:e['classes']=classes
index['methodTables']=tables;(p/'index.json').write_text(json.dumps(index,ensure_ascii=False,indent=2))
print('Windows method tables',len(tables),'named',sum(bool(t['classes']) for t in tables))
with (p/'methods.tsv').open('w') as f:
 f.write('address\tclass\tmethod\n')
 for m in index['methods']:f.write(f"{m['address']}\t{','.join(m.get('classes',[]))}\t{m['name']}\n")
