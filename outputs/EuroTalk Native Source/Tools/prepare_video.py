"""Decode original course movies; preserve each original frame rate.
Cue timecodes use 30 units/sec, verified in recovered tc2frames SuperTalk.
"""
from pathlib import Path
from tempfile import TemporaryDirectory
import subprocess,json,hashlib
root=Path(__file__).resolve().parents[1];data=root.parents[1]/'outputs/EuroTalk Data/Disc/data';out=root/'Resources/video';out.mkdir(exist_ok=True)
manifest={}
def tc(s):
 h,m,s,f=map(int,s.split(':'));return h*3600+m*60+s+f/30
for voice,folder,name in [('m1','videom/male1','male'),('m2','videom/male2','male'),('f1','videof/female1','female'),('f2','videof/female2','female')]:
 # The longer Windows movies have separate PC timecodes for both presenters.
 pc = data/folder/('PC'+name.title()+'.txt')
 timing = pc if pc.exists() else data/folder/(name.title()+'.txt')
 src = data/folder/(name.title()+'.wmv' if pc.exists() else name+'.avi')
 fps = 25 if pc.exists() else 15
 dest=out/voice;dest.mkdir(exist_ok=True)
 with TemporaryDirectory(dir=dest) as tmp:
  subprocess.run(['ffmpeg','-nostdin','-v','error','-i',str(src),'-an','-fps_mode','passthrough','-start_number','0',str(Path(tmp)/'%04d.png')],check=True)
  frames = sorted(Path(tmp).glob('*.png'))
  if pc.exists():
   from PIL import Image
   with Image.open(frames[-1]) as frame:
    if all(high < 10 for _, high in frame.convert("RGB").getextrema()):
     frames.pop()
  if len(frames) != {'m1':196, 'm2':308, 'f1':191, 'f2':522}[voice]:
   raise ValueError(f'Unexpected presenter frame count for {voice}')
  for frame in frames:
   frame.replace(dest/frame.name)
  for old in dest.glob('[0-9][0-9][0-9][0-9].png'):
   if int(old.stem) >= len(frames):
    old.unlink()
 cues={}
 for line in timing.read_text().splitlines():
  kind,start,end=line.split('|');cues[kind]=[tc(start),tc(end)]
 manifest[voice]={'movie':src.name,'timing':timing.name,'fps':fps,'count':len(list(dest.glob('*.png'))),'cues':cues,'sourceSHA256':hashlib.sha256(src.read_bytes()).hexdigest()}
(out/'manifest.json').write_text(json.dumps(manifest,indent=2))
from prepare_scene_movies import prepare
prepare(data, out)
print(manifest)
from prepare_actor_alpha import prepare_folder
print("Actor matte:", prepare_folder(root/'Resources'))
