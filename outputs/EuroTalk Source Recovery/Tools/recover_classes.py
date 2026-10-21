from pathlib import Path
import pefile,struct,re,json
p=Path('outputs/EuroTalk Source Recovery/Windows');b=(p/'TalkNow.exe').read_bytes();pe=pefile.PE(data=b);base=pe.OPTIONAL_HEADER.ImageBase;r=json.loads((p/'index.json').read_text())
def offset(va):
 if not base<=va<base+pe.OPTIONAL_HEADER.SizeOfImage:raise ValueError('bad VA')
 return pe.get_offset_from_rva(va-base)
def ptr(va):return struct.unpack_from('<I',b,offset(va))[0]
def short(va):
 o=offset(va);n=b[o];s=b[o+1:o+1+n].decode('ascii');assert re.fullmatch(r'T\w{1,100}',s);return s
classes=[]
for t in r['methodTables']:
 methodva=base+pe.get_rva_from_offset(t['start']-2)
 for m in re.finditer(re.escape(struct.pack('<I',methodva)),b):
  try:
   vmt=base+pe.get_rva_from_offset(m.start())+52
   name=short(ptr(vmt-44))
   if name not in t['classes']:continue
   parentRef=ptr(vmt-36);parentVmt=ptr(parentRef) if parentRef else 0
   parent=short(ptr(parentVmt-44)) if parentVmt else None
   classes.append(dict(name=name,parent=parent,vmt=hex(vmt),instanceSize=ptr(vmt-40),methods=t['methods']))
  except Exception:continue
(p/'classes.json').write_text(json.dumps(classes,ensure_ascii=False,indent=2))
print('Class inheritance recovered',len(classes));print([(c['name'],c['parent']) for c in classes[-12:]])
