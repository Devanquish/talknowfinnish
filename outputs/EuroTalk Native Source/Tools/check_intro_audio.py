"""Verify installed help1/2/3 recordings against the disc. Decode to a null sink."""
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import subprocess

out = Path(__file__).resolve().parents[2]
original = out/"EuroTalk Data/Disc/data/sources"
installed = out/"EuroTalk Finnish — Talk Now.app/Contents/Resources/Original Disc Data/data/sources"

def recording(root,language,n):
    folder = root/(language+"source")/"general/aif"
    files = {f.name.lower():f for f in folder.iterdir()}
    for ext in ("aif","mp3"):
        key = f"{language}help{n}.{ext}"
        if key in files:
            return files[key]
    return None

def check(pair):
    language,n = pair
    ref = recording(original,language,n)
    actual = recording(installed,language,n)
    if ref is None and actual is None:
        return pair
    if not ref or not actual or not ref.stat().st_size or ref.read_bytes()!=actual.read_bytes():
        raise ValueError(f"Disc mismatch: {language} help{n}")
    subprocess.run(["ffmpeg","-nostdin","-v","error","-xerror","-i",str(actual),
                    "-map","0:a:0","-f","null","-"],check=True)

if __name__ == "__main__":
    languages = (original/"sources.TXT").read_text().split()
    if languages != (installed/"sources.TXT").read_text().split():
        raise ValueError("Source language list mismatch")
    with ThreadPoolExecutor(max_workers=3) as pool:
        missing = [item for item in pool.map(check,[(i,n) for i in languages for n in (1,2,3)]) if item]
    print(len(languages),"languages,",3*len(languages)-len(missing),"identical recordings decoded. Absent on both:",missing)
