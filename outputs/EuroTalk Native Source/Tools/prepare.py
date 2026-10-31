from pathlib import Path
import json,copy,re,hashlib,shutil,os
from PIL import Image
from prepare_name_entry import prepare_name_entry
ROOT=Path(__file__).resolve().parents[1]; WORK=ROOT.parents[1]
recovery=Path(os.environ.get('EUROTALK_RECOVERY', WORK/'outputs/EuroTalk Source Recovery/Windows'))
data=Path(os.environ.get('EUROTALK_DISC', WORK/'outputs/EuroTalk Data/Disc/data'))
prepare_name_entry(ROOT,data)
out=ROOT/'Resources';out.mkdir(exist_ok=True);(out/'assets').mkdir(exist_ok=True)
forms={o['className'].lower():o for f in (recovery/'forms').glob('*.json') for o in [json.loads(f.read_text())]}
classes={o['name'].lower():o for o in json.loads((recovery/'classes.json').read_text())}
files={str(p.relative_to(data)).lower():p for p in data.rglob('*') if p.is_file()}; assets={};missing=[]
def merge(base,child):
 b=copy.deepcopy(base);b.update({k:v for k,v in child.items() if k not in ('children','properties')});b['properties'].update(child['properties']);lookup={c['name'].lower():i for i,c in enumerate(b['children'])}
 for c in child['children']:
  if c['name'].lower() in lookup:
   i=lookup[c['name'].lower()];b['children'][i]=merge(b['children'][i],c)
  else:b['children'].append(copy.deepcopy(c))
 return b
def resolve(k):
 o=forms[k];parent=(classes.get(k,{}).get('parent') or '').lower()
 return merge(resolve(parent),o) if o['inherited'] and parent in forms else copy.deepcopy(o)
def walk(o):
 yield o
 for c in o['children']:yield from walk(c)
def asset(props):
 path=props.get('DIB.FilePath','').replace('\\','/').lower()
 # StartNew's iPod promotion art is shared with the older source-2 release
 # and is not present in Finnish source-7. Keep those two original files.
 if not path.startswith('sources/2source/general/ipod'):
  path=re.sub(r'sources/(\d+)source/', lambda m: 'sources/13source/' if m.group(1)=='6' else 'sources/7source/',path)
 # The Finnish disc keeps the shared start control under the older source-5
 # folder; inherited Start forms still name it xstartbtn.
 if path == 'sources/7source/general/xstartbtn.png':
  path = 'sources/5source/general/startbtn.png'
 # Some shared forms retain the target-40 path from the larger Talk Now
 # catalogue.  This single-disc Finnish release ships the same artwork in
 # target-13; resolve that alias before recording an asset as missing.
 path=re.sub(r'^targets/target40/', 'targets/target13/', path)
 path=re.sub(r'/learn\d+\.png$', '/learn13.png', path)
 if not path:return None
 src=files.get(path)
 if not src:
  missing.append(path);return None
 key=path+'|'+str(props.get('DIB.Transparent',False));name=hashlib.sha256(key.encode()).hexdigest()[:20]+'.png'
 if key not in assets:
  try:
   im=Image.open(src).convert('RGBA')
   if props.get('DIB.Transparent'):
    corner=im.getpixel((0,im.height-1))[:3]
    color=props.get('DIB.TransparentColor')
    if isinstance(color,int):corner=(color & 255,(color >> 8) & 255,(color >> 16) & 255)
    elif color=='clWhite':corner=(255,255,255)
    pixels=im.load()
    for y in range(im.height):
     for x in range(im.width):
      p=pixels[x,y]
      if p[:3]==corner:pixels[x,y]=(p[0],p[1],p[2],0)
   im.save(out/'assets'/name);assets[key]={'source':path,'file':name,'width':im.width,'height':im.height,'sourceSHA256':hashlib.sha256(src.read_bytes()).hexdigest()}
  except Exception as e:missing.append(path+':'+str(e));return None
 return assets[key]
compiled={}
for k in forms:
 o=resolve(k);lists={}
 for n in walk(o):
  p=n['properties']
  if 'DIBImages' in p:lists[n['name']]=[asset(c['properties']) for c in p['DIBImages']['collection']]
 o['imageLists']=lists;compiled[o['className']]=o
(out/'forms.json').write_text(json.dumps(compiled,ensure_ascii=False))
(out/'asset-index.json').write_text(json.dumps(assets,ensure_ascii=False,indent=2))
(out/'unresolved-assets.json').write_text(json.dumps(sorted(set(missing)),ensure_ascii=False,indent=2))
print('Forms',len(compiled),'assets',len(assets),'unresolved',len(set(missing)),flush=True)

# Food practice dynamic images and audio are addressed by the original item IDs.
food={}
for n in range(1,42):
 item={}
 for key,path,transparent in [('button',f'interface/food/practice/foodbuts/btn{n}.png',True),('picture',f'interface/food/images/fd{n}.png',False),('source',f'sources/7source/fd/fd{n}.png',True),('target',f'sources/13source/fd/fd{n}.png',True)]:
  # Already-localized dynamic resources bypass source-language replacement.
  props={'DIB.FilePath':path,'DIB.Transparent':transparent}
  if key=='target':props['DIB.FilePath']=f'sources/6source/fd/fd{n}.png'
  item[key]=asset(props)
 for voice in ['m','f']:
  src=files[f'targets/target13/fd/{voice}fd{n}.aif']
  (out/'audio').mkdir(exist_ok=True);shutil.copy2(src,out/'audio'/src.name)
 food[str(n)]=item
(out/'food.json').write_text(json.dumps(food,ensure_ascii=False))
(out/'asset-index.json').write_text(json.dumps(assets,ensure_ascii=False,indent=2))

for voice,sub,name in [('m','videom/male2','actor.png'),('f','videof/female2','actor.png')]:
 im=Image.open(data/sub/name).convert('RGBA');im.save(out/f'{voice}-actor.png')

# Original hard-game screens and button placement, not reconstructed artwork.
import configparser
cfg=configparser.ConfigParser();cfg.read(data/'interface/food/hard/game.ini')
hard=[]
for n in range(1,11):
 hard.append({'background':asset({'DIB.FilePath':f'interface/food/hard/screens/bg{n}.png'}), 'buttons':[list(map(int,v.split(','))) for k,v in cfg[f'screen{n}'].items()]})
(out/'food-hard.json').write_text(json.dumps(hard))
for section,folder in [('Body','body'),('Shopping','shopping')]:
 cfg_extra=configparser.ConfigParser();cfg_extra.read(data/f'interface/{folder}/hard/game.ini')
 button_asset=asset({'DIB.FilePath':f'interface/{folder}/hard/button.png','DIB.Transparent':True})
 screens=[]
 for n in range(1,11):
  screens.append({'background':asset({'DIB.FilePath':f'interface/{folder}/hard/screens/bg{n}.png'}),
                  'base':asset({'DIB.FilePath':f'interface/{folder}/hard/bg.png'}),
                  'button':button_asset,
                  'buttons':[list(map(int,v.split(','))) for k,v in cfg_extra[f'screen{n}'].items()]})
 (out/f'{folder}-hard.json').write_text(json.dumps(screens))
(out/'asset-index.json').write_text(json.dumps(assets,ensure_ascii=False,indent=2))
for src in (data/'targets/target13/common').glob('*.aif'):shutil.copy2(src,out/'audio'/src.name)
(out/'asset-index.json').write_text(json.dumps(assets,ensure_ascii=False,indent=2))
easy={}
for n in range(1,42):
 easy[str(n)]={k:asset({'DIB.FilePath':path,'DIB.Transparent':True}) for k,path in [('small',f'interface/food/smallimages/fd{n}.png'),('shelf',f'interface/food/easy/shelf/fd{n}shel.png')]}
easy['potBackground']=asset({'DIB.FilePath':'interface/food/easy/cauldronbg.png'})
(out/'food-easy.json').write_text(json.dumps(easy))
for src in (data/'interface/food/easy/sounds').iterdir():
 if src.suffix.lower()=='.wav':shutil.copy2(src,out/'audio'/src.name.lower())
shutil.copy2(data/'interface/common/sounds/bing.wav',out/'audio/bing.wav')
shutil.copy2(data/'interface/common/sounds/applause.WAV',out/'audio/applause.wav')
shutil.copy2(data/'interface/common/sounds/camera.WAV',out/'audio/camera.wav')
shutil.copy2(data/'interface/common/sounds/click.WAV',out/'audio/click.wav')
shutil.copy2(data/'interface/numbers/hard/spin.WAV',out/'audio/spin.wav')
shutil.copy2(data/'interface/numbers/hard/pop.WAV',out/'audio/pop.wav')
shutil.copy2(data/'interface/body/easy/sparkfx.wav',out/'audio/sparkfx.wav')
(out/'asset-index.json').write_text(json.dumps(assets,ensure_ascii=False,indent=2))
for src in (data/'targets/target13/sc').glob('*.aif'):shutil.copy2(src,out/'audio'/src.name)
shutil.copy2(data/'sources/7source/general/aif/7wdone.mp3',out/'audio/7wdone.mp3')
# TForm_NewUser__DIBBS_HelpClick plays this original Finnish welcome cue
# before opening help sheet 35 and continuing to the name chooser.
shutil.copy2(data/'sources/7source/general/aif/7help2.mp3',out/'audio/7help2.mp3')

help_assets={str(n):asset({'DIB.FilePath':f'sources/7source/help/help{n}.png','DIB.Transparent':True,'DIB.TransparentColor':33554431}) for n in range(1,40)}
(out/'help.json').write_text(json.dumps(help_assets))
(out/'asset-index.json').write_text(json.dumps(assets,ensure_ascii=False,indent=2))

colours_hard={}
for n in range(1,13):
 colours_hard[str(n)]={
  'carCovered':asset({'DIB.FilePath':f'interface/colours/hard/cars/car{n}b.png'}),
  'car':asset({'DIB.FilePath':f'interface/colours/hard/cars/car{n}.png'}),
  'camera':asset({'DIB.FilePath':f'interface/colours/hard/cameras/camera{n}.png','DIB.Transparent':True,'DIB.TransparentColor':33554431}),
 }
(out/'colours-hard.json').write_text(json.dumps(colours_hard))
(out/'asset-index.json').write_text(json.dumps(assets,ensure_ascii=False,indent=2))

numbers_easy={}
for n in range(1,21):
 numbers_easy[str(n)]=asset({'DIB.FilePath':f'interface/numbers/easy/table/{n}.png','DIB.Transparent':True,'DIB.TransparentColor':30212095})
(out/'numbers-easy.json').write_text(json.dumps(numbers_easy))
(out/'asset-index.json').write_text(json.dumps(assets,ensure_ascii=False,indent=2))

body_easy={}
for n in range(1,11):
 body_easy[str(n)]=asset({'DIB.FilePath':f'interface/body/easy/jars/fg{n}.png','DIB.Transparent':True,'DIB.TransparentColor':33554431})
(out/'body-easy.json').write_text(json.dumps(body_easy))
(out/'asset-index.json').write_text(json.dumps(assets,ensure_ascii=False,indent=2))

shopping_easy={}
for n in range(1,42):
 shopping_easy[str(n)]={
  'small':asset({'DIB.FilePath':f'interface/shopping/smallimages/{n}.png','DIB.Transparent':True,'DIB.TransparentColor':33554431}),
  'shelf':asset({'DIB.FilePath':f'interface/shopping/easy/conveyor/small{n}.png','DIB.Transparent':True,'DIB.TransparentColor':17308201}),
 }
(out/'shopping-easy.json').write_text(json.dumps(shopping_easy))
(out/'asset-index.json').write_text(json.dumps(assets,ensure_ascii=False,indent=2))
shutil.copy2(data/'interface/shopping/easy/cashtill.wav',out/'audio/cashtill.wav')

# The quiz stores its picture catalog in eight 100-ID ranges. Menu Tag=0
# selects the whole catalog; Tags 1...8 select one original category.
quiz_catalog={}
for category,prefix,count in [(1,'fw',44),(2,'fd',41),(3,'co',12),(4,'fg',18),(5,'sc',20),(6,'t',36),(7,'sh',49),(8,'cy',24)]:
 quiz_catalog[str(category)]={str(n):asset({'DIB.FilePath':f'interface/memory/pics/{prefix}/{prefix}{n}.png','DIB.Transparent':True,'DIB.TransparentColor':33554431}) for n in range(1,count+1)}
 quiz_catalog[str(category)]['icon']=asset({'DIB.FilePath':f'interface/memory/icons/{prefix}icon.png','DIB.Transparent':True,'DIB.TransparentColor':33554431})
quiz_catalog['0']={'icon':asset({'DIB.FilePath':'interface/memory/icons/allicon.png','DIB.Transparent':True,'DIB.TransparentColor':33554431})}
(out/'quiz.json').write_text(json.dumps(quiz_catalog,ensure_ascii=False))
(out/'asset-index.json').write_text(json.dumps(assets,ensure_ascii=False,indent=2))
for name in ('gong.wav','dingding.wav'):
 shutil.copy2(data/'interface/memory/hard'/name,out/'audio'/name)

actor_catalog={}
for voice,folder in [('m','videom'),('f','videof')]:
 actor_catalog[voice]={}
 for n in (1,2):
  base=f'{folder}/{"male" if voice=="m" else "female"}{n}'
  actor_catalog[voice][str(n)]={
   'thumb':asset({'DIB.FilePath':f'{base}/thumb.png','DIB.Transparent':True,'DIB.TransparentColor':33554431}),
   'portrait':asset({'DIB.FilePath':f'{base}/actor.png','DIB.Transparent':True,'DIB.TransparentColor':33554431}),
  }
(out/'actors.json').write_text(json.dumps(actor_catalog,ensure_ascii=False))
(out/'asset-index.json').write_text(json.dumps(assets,ensure_ascii=False,indent=2))

speak_catalog={}
for section,prefix,folder,order in [
 ('Words','fw','firstwords',list(range(1,45))),('Food','fd','food',list(range(1,42))),
 ('Colours','co','colours',list(range(1,13))),('Phrases','use','phrases',list(range(1,31))),
 ('Body','fg','body',list(range(1,19))),('Numbers','nu','numbers',list(range(1,21))),
 ('Time','t','time',json.loads((out/'practice-tables.json').read_text())['time'][1::2]),
 ('Shopping','sh','shopping',json.loads((out/'practice-tables.json').read_text())['shopping']),
 ('Countries','cy','countries',list(range(1,25)))]:
 items={}
 for n in order:
  filename=f'{prefix}{n}.png' if section!='Shopping' else f'{n}.png'
  items[str(n)]=asset({'DIB.FilePath':f'interface/{folder}/smallimages/{filename}','DIB.Transparent':True,'DIB.TransparentColor':33554431})
 speak_catalog[section]={'prefix':prefix,'order':order,'items':items}
(out/'speak.json').write_text(json.dumps(speak_catalog,ensure_ascii=False))
(out/'asset-index.json').write_text(json.dumps(assets,ensure_ascii=False,indent=2))

award_assets={}
for name in ('awardok','awardno','batext','satext','gatext'):
 award_assets[name]=asset({'DIB.FilePath':f'sources/7source/general/{name}.png','DIB.Transparent':True,'DIB.TransparentColor':33554431})
for name in ('toplogo','botlogo','leftsig','rightsig','bronze','silver','gold','score'):
 award_assets[name]=asset({'DIB.FilePath':f'interface/award/certificate/{name}.png','DIB.Transparent':True,'DIB.TransparentColor':33554431})
(out/'award.json').write_text(json.dumps(award_assets,ensure_ascii=False))
(out/'asset-index.json').write_text(json.dumps(assets,ensure_ascii=False,indent=2))
for name in ('bading.WAV','sading.WAV','gading.WAV','scale.WAV'):
 shutil.copy2(data/'interface/award'/name,out/'audio'/name.lower())

(out/'docs').mkdir(exist_ok=True)
for name in ('Licence.rtf','PCReadMe.rtf'):
 shutil.copy2(data.parent/name,out/'docs'/name)

country_easy={}
for n in range(1,25):
 country_easy[str(n)]={
  'flag':asset({'DIB.FilePath':f'interface/countries/images/cy{n}.png','DIB.Transparent':True}),
  'map':asset({'DIB.FilePath':f'interface/countries/easy/maps/map{n}.png'}),
 }
(out/'countries-easy.json').write_text(json.dumps(country_easy))
(out/'asset-index.json').write_text(json.dumps(assets,ensure_ascii=False,indent=2))

# All learning sections; original recording IDs and ordering, no generated speech.
tables=json.loads((out/'practice-tables.json').read_text())
configs={'Words':('fw','firstwords',list(range(1,45))), 'Phrases':('use','phrases',list(range(1,31))), 'Colours':('co','colours',list(range(1,13))), 'Body':('fg','body',list(range(1,19))), 'Numbers':('nu','numbers',list(range(21))), 'Time':('t','time',tables['time'][1::2]), 'Shopping':('sh','shopping',tables['shopping']), 'Countries':('cy','countries',list(range(1,25)))}
practice={}
for section,(prefix,folder,order) in configs.items():
 items={}
 for n in order:
  item={}
  for key,lang in [('source',7),('target',6)]:
   item[key]=asset({'DIB.FilePath':f'sources/{lang}source/{prefix}/{prefix}{n}.png','DIB.Transparent':True,'DIB.TransparentColor':33554431})
  picture={'Words':f'interface/firstwords/images/fw{n}.png','Phrases':f'interface/phrases/images/use{n}.png','Colours':f'interface/colours/images/co{n}.png','Numbers':f'interface/numbers/images/{n}.png','Shopping':f'interface/shopping/images/{n}.png','Countries':f'interface/countries/practice/mgcountries/mg{n}.png'}.get(section)
  if picture:item['picture']=asset({'DIB.FilePath':picture,'DIB.Transparent':section=='Countries','DIB.TransparentColor':33554431})
  if section=='Shopping':item['button']=asset({'DIB.FilePath':f'interface/shopping/practice/shopbuts/{n}.png','DIB.Transparent':True})
  for voice in ['m','f']:
   src=files[f'targets/target13/{prefix}/{voice}{prefix}{n}.aif'];shutil.copy2(src,out/'audio'/src.name)
  assert all(v is not None for v in item.values()), (section,n,item)
  items[str(n)]=item
 practice[section]={'prefix':prefix,'order':order,'items':items}
# Flags are a horizontal strip with original 135-pixel hit cells.
flags=Image.open(files['interface/countries/practice/flagsx24.png']).convert('RGBA')
for n in range(1,25):
 name=f'country-flag-{n}.png';flags.crop(((n-1)*135,0,n*135,80)).save(out/'assets'/name)
 practice['Countries']['items'][str(n)]['flag']={'file':name,'width':135,'height':80}
(out/'practice.json').write_text(json.dumps(practice))
(out/'asset-index.json').write_text(json.dumps(assets,ensure_ascii=False,indent=2))

# The original print forms specify the section artwork, picture family and item count.
# Preserve the same item order and source/target text bitmaps for native printing.
print_catalog={}
for section in ['Words','Food','Colours','Phrases','Body','Numbers','Time','Shopping','Countries']:
 form=compiled[f'TForm_{section}Print']
 section_icon=form['imageLists']['DIBVIL_Specific'][0]
 order=list(range(1,42)) if section=='Food' else [n for n in practice[section]['order'] if section!='Numbers' or n>0]
 entries=[]
 for n in order:
  original=food[str(n)] if section=='Food' else practice[section]['items'][str(n)]
  picture={'Body':f'interface/body/smallimages/fg{n}.png',
           'Numbers':f'interface/numbers/smallimages/nu{n}.png',
           'Time':f'interface/time/smallimages/t{n}.png',
           'Countries':f'interface/countries/images/cy{n}.png'}.get(section)
  item={key:original[key] for key in ['source','target']}
  item['picture']=asset({'DIB.FilePath':picture,'DIB.Transparent':True}) if picture else original['picture']
  assert all(item.values()),(section,n)
  entries.append(item)
 print_catalog[section]={'icon':section_icon,'items':entries}
(out/'print.json').write_text(json.dumps(print_catalog))
(out/'asset-index.json').write_text(json.dumps(assets,ensure_ascii=False,indent=2))

# Dynamic original artwork for the next porting target, Colours Easy.
# The form contains only a few initial frames; handlers load all 12 variants.
colour_easy={}
for n in range(1,13):
 colour_easy[str(n)]={
  'colour':asset({'DIB.FilePath':f'interface/colours/easy/colours/co{n}.png','DIB.Transparent':True}),
  'car':asset({'DIB.FilePath':f'interface/colours/easy/cars/co{n}x.png','DIB.Transparent':True}),
  'brush':asset({'DIB.FilePath':f'interface/colours/easy/brushes/brush{n}.png','DIB.Transparent':True}),
 }
(out/'colours-easy.json').write_text(json.dumps(colour_easy))
(out/'asset-index.json').write_text(json.dumps(assets,ensure_ascii=False,indent=2))

# TForm_Records initially embeds the Gold image, but the Delphi handler
# replaces it at runtime with the matching 94×94 medal for the learner's
# accumulated score.  Preserve all three supplied source images explicitly.
records_medals={
 'bronze':asset({'DIB.FilePath':'interface/records/bronze.png'}),
 'silver':asset({'DIB.FilePath':'interface/records/silver.png'}),
 'gold':asset({'DIB.FilePath':'interface/records/gold.png'}),
}
(out/'records-medals.json').write_text(json.dumps(records_medals,ensure_ascii=False))
(out/'asset-index.json').write_text(json.dumps(assets,ensure_ascii=False,indent=2))
