#!/usr/bin/env python3
"""Run code-only diagnostics using the last release's resources. Rebuild after asset changes."""
import fcntl
import hashlib
import json
from pathlib import Path
import re
import shutil
import subprocess
import sys
import time

root = Path(__file__).resolve().parents[1]
release = root.parent / "EuroTalk Finnish — Talk Now.app" / "Contents"
tests = sys.argv[1:] or ["--interaction-test"]
if not all(re.fullmatch(r"--[a-z0-9-]+-test", t) and
           f'"{t}"' in (root / "Sources/EuroTalk.swift").read_text() for t in tests):
    sys.exit("Pass diagnostic flags only, e.g. --interaction-test --game-result-test")
if not (release / "Resources/asset-index.json").is_file():
    sys.exit("Build the app with Tools/build.sh first")
key = hashlib.sha256(str(root).encode()).hexdigest()[:16]
cache = Path.home() / "Library/Caches/EuroTalkChecks" / key
cache.mkdir(parents=True, exist_ok=True)
lock = (cache / "lock").open("a")
fcntl.flock(lock, fcntl.LOCK_EX)
bundle = cache / "Check.app/Contents"
binary = bundle / "MacOS/EuroTalk"
binary.parent.mkdir(parents=True, exist_ok=True)
shutil.copyfile(release / "Info.plist", bundle / "Info.plist")
resources = bundle / "Resources"
if not resources.is_symlink():
    resources.symlink_to(release / "Resources")
sources = sorted((root / "Sources").glob("*.swift"))
outputs = {"": {"swift-dependencies": str(cache / "master.swiftdeps")}}
for src in sources:
    outputs[str(src)] = {"object": str(cache / (src.stem + ".o")),
                         "swift-dependencies": str(cache / (src.stem + ".swiftdeps"))}
mapping = cache / "outputs.json"
mapping.write_text(json.dumps(outputs))
start = time.monotonic()
subprocess.run(["xcrun", "swiftc", "-Onone", "-incremental", "-j4",
                "-output-file-map", mapping, "-target", "arm64-apple-macosx13.0",
                "-framework", "AppKit", "-framework", "AVFoundation",
                *sources, "-o", binary], check=True)
print(f"Debug build {time.monotonic()-start:.2f}s", flush=True)
for test in tests:
    if test in {"--label-test", "--award-voice-test", "--scene-rounds-test", "--number-rounds-test", "--name-entry-test", "--language-test", "--document-layout-test"}:
        folder = cache / test[2:-5]
        subprocess.run([binary, test, folder], check=True)
        print(f"{test} snapshots: {folder}", flush=True)
    else:
        subprocess.run([binary, test], check=True)
