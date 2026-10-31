"""Decode original Sorenson movies losslessly; preserve native 25 fps.
Cue timecodes use 30 units/sec, verified in recovered tc2frames SuperTalk.
"""
from pathlib import Path
import subprocess,json,hashlib
root=Path(__file__).resolve().parents[1];data=root.parents[1]/'outputs/EuroTalk Data/Disc/data';out=root/'Resources/video';out.mkdir(exist_ok=True)
manifest={}
def tc(s):
 h,m,s,f=map(int,s.split(':'));return h*3600+m*60+s+f/30
for voice,folder,name in [('m1','videom/male1','male'),('m2','videom/male2','male'),('f1','videof/female1','female'),('f2','videof/female2','female')]:
 src=data/folder/(name+'.mov')
 probe=subprocess.run(['ffprobe','-v','error','-show_entries','stream=codec_name','-of','default=nw=1',str(src)],capture_output=True,text=True)
 if probe.returncode!=0:src=data/folder/(name+'.avi')
 dest=out/voice;dest.mkdir(exist_ok=True)
 subprocess.run(['ffmpeg','-y','-v','error','-i',str(src),'-vf','fps=25','-fps_mode','cfr','-start_number','0',str(dest/'%04d.png')],check=True)
 cues={}
 for line in (data/folder/(name+'.txt')).read_text().splitlines():
  kind,start,end=line.split('|');cues[kind]=[tc(start),tc(end)]
 manifest[voice]={'fps':25,'count':len(list(dest.glob('*.png'))),'cues':cues,'sourceSHA256':hashlib.sha256(src.read_bytes()).hexdigest()}
(out/'manifest.json').write_text(json.dumps(manifest,indent=2))
frank_source=data/'interface/body/easy/frank.avi'
frank_dest=out/'frank';frank_dest.mkdir(exist_ok=True)
subprocess.run(['ffmpeg','-y','-v','error','-i',str(frank_source),'-vf','fps=25','-fps_mode','cfr','-start_number','0',str(frank_dest/'%04d.png')],check=True)
(frank_dest/'manifest.json').write_text(json.dumps({'fps':25,'count':len(list(frank_dest.glob('*.png'))),'sourceSHA256':hashlib.sha256(frank_source.read_bytes()).hexdigest()}))

# Countries Practice plays a country-specific cue from the supplied MPEG-1
# globe movie.  Keep its native 25 fps and translate the original 30-unit
# cue timecode file into seconds for AppKit rendering.
globe_source=data/'interface/countries/practice/globe.mpg'
globe_dest=out/'globe';globe_dest.mkdir(exist_ok=True)
subprocess.run(['ffmpeg','-y','-v','error','-i',str(globe_source),'-vf','fps=25','-fps_mode','cfr','-start_number','0',str(globe_dest/'%04d.png')],check=True)
globe_cues={}
for line in (data/'interface/countries/practice/globe.txt').read_text().splitlines():
    name,start,end=line.strip().split('|');globe_cues[name.lower()]=[tc(start),tc(end)]
(globe_dest/'manifest.json').write_text(json.dumps({'fps':25,'count':len(list(globe_dest.glob('*.png'))),'cues':globe_cues,'sourceSHA256':hashlib.sha256(globe_source.read_bytes()).hexdigest()}))
print(manifest)
from prepare_actor_alpha import prepare_folder
print("Actor matte:", prepare_folder(root/'Resources'))
