from pathlib import Path
import pefile,json,struct,re,hashlib
out=Path('outputs/EuroTalk Source Recovery/Windows');out.mkdir(parents=True,exist_ok=True)
p=Path('outputs/EuroTalk Data/prefix/drive_c/Program Files (x86)/EuroTalk/TalkNowPlus/TalkNow.exe');data=p.read_bytes();pe=pefile.PE(data=data)
(out/'TalkNow.exe').write_bytes(data)
class Reader:
 def __init__(self,b,name):self.b=b;self.i=4;self.name=name;self.n=0
 def get(self,n):
  if n<0 or self.i+n>len(self.b):raise ValueError(f'Unexpected end at {self.i}')
  v=self.b[self.i:self.i+n];self.i+=n;return v
 def u8(self):return self.get(1)[0]
 def num(self,fmt):return struct.unpack('<'+fmt,self.get(struct.calcsize('<'+fmt)))[0]
 def s(self):return self.get(self.u8()).decode('cp1252',errors='replace')
 def val(self):
  t=self.u8()
  if t==0:return None
  if t==1:
   a=[]
   while self.b[self.i]:a.append(self.val())
   self.i+=1;return a
  if t in [2,3,4,15,16,17,19]:return self.num({2:'b',3:'h',4:'i',15:'f',16:'q',17:'d',19:'q'}[t])
  if t==5:return {'extended80_hex':self.get(10).hex()}
  if t in [6,7]:return self.s()
  if t==8:return False
  if t==9:return True
  if t==10:
   b=self.get(self.num('I'));self.n+=1;name=f'{self.name}_{self.n:03}.bin';(out/'binary').mkdir(exist_ok=True);(out/'binary'/name).write_bytes(b);return {'binary':f'binary/{name}','bytes':len(b),'sha256':hashlib.sha256(b).hexdigest()}
  if t==11:
   a=[]
   while (s:=self.s()):a.append(s)
   return {'set':a}
  if t in [12,20]:return self.get(self.num('I')).decode('utf-8' if t==20 else 'cp1252',errors='replace')
  if t==13:return {'identifier':'nil'}
  if t==14:
   a=[]
   while self.b[self.i]:
    pos=None
    if self.b[self.i] in [2,3,4]:pos=self.val()
    assert self.u8()==1
    a.append({'position':pos,'properties':self.props()})
   self.i+=1;return {'collection':a}
  if t==18:return self.get(self.num('I')*2).decode('utf-16-le')
  raise ValueError(f'Unknown value {t} at {self.i-1}')
 def props(self):
  p={}
  while (s:=self.s()):p[s]=self.val()
  return p
 def obj(self):
  flags=0;pos=None
  if self.b[self.i]&0xf0==0xf0:
   flags=self.u8()&0x0f
   if flags&2:pos=self.val()
  cls=self.s();name=self.s();props=self.props();children=[]
  while self.b[self.i]!=0:children.append(self.obj())
  self.i+=1
  return dict(className=cls,name=name,inherited=bool(flags&1),inline=bool(flags&4),childPosition=pos,properties=props,children=children)
def display(o,level=0):
 pad='  '*level;lines=[pad+('inherited' if o['inherited'] else 'object')+f" {o['name']}: {o['className']}"]
 for k,v in o['properties'].items():lines.append(pad+'  '+k+' = '+json.dumps(v,ensure_ascii=False))
 for ch in o['children']:lines+=display(ch,level+1)
 return lines+[pad+'end']
resources=[];forms=[];errors=[]
for typ in pe.DIRECTORY_ENTRY_RESOURCE.entries:
 for name in typ.directory.entries:
  for lang in name.directory.entries:
   e=lang.data.struct;b=pe.get_data(e.OffsetToData,e.Size);n=str(name.name or name.id);t=str(typ.name or typ.id)
   path=out/'resources'/t/f'{n}_{lang.id}.bin';path.parent.mkdir(parents=True,exist_ok=True);path.write_bytes(b)
   resources.append(dict(type=t,name=n,language=lang.id,size=len(b),path=str(path.relative_to(out))))
   if b.startswith(b'TPF0'):
    try:
     r=Reader(b,n);o=r.obj();o['resource']=n;o['parsedBytes']=r.i;o['resourceBytes']=len(b);forms.append(o)
     d=out/'forms';d.mkdir(exist_ok=True);(d/f'{n}.json').write_text(json.dumps(o,ensure_ascii=False,indent=2));(d/f'{n}.dfm.txt').write_text('\n'.join(display(o))+'\n')
     if any(b[r.i:]):errors.append({'name':n,'error':f'Unparsed nonzero bytes: {len(b)-r.i}'})
    except Exception as ex:errors.append({'name':n,'error':str(ex)})
methods=[]
# Delphi method table entry: record length (u16), code VA (u32), shortstring name.
for m in re.finditer(rb'[A-Za-z_][A-Za-z_0-9]{2,100}',data):
 s=m.start();name=m.group().decode('ascii');n=len(name)
 if s<7 or data[s-1]!=n:continue
 size=struct.unpack_from('<H',data,s-7)[0];va=struct.unpack_from('<I',data,s-5)[0];rva=va-pe.OPTIONAL_HEADER.ImageBase
 sec=pe.get_section_by_rva(rva) if rva>=0 else None
 if size!=7+n or sec is None or not sec.Characteristics&0x20000000:continue
 methods.append(dict(name=name,address=f'0x{va:08x}',fileOffset=pe.get_offset_from_rva(rva),tableOffset=s-7))
imports=[dict(dll=e.dll.decode(),functions=[i.name.decode() if i.name else f'ordinal:{i.ordinal}' for i in e.imports]) for e in pe.DIRECTORY_ENTRY_IMPORT]
report=dict(sha256=hashlib.sha256(data).hexdigest(),imageBase=pe.OPTIONAL_HEADER.ImageBase,entryPoint=pe.OPTIONAL_HEADER.AddressOfEntryPoint+pe.OPTIONAL_HEADER.ImageBase,resources=resources,forms=len(forms),errors=errors,methods=methods,imports=imports)
(out/'index.json').write_text(json.dumps(report,ensure_ascii=False,indent=2))
print('resources',len(resources),'forms',len(forms),'method entries',len(methods),'errors',errors)
