"""Exercise both disc configurations without changing the app or the user's profile."""
from pathlib import Path
import subprocess
import sys
import tempfile

binary = Path(sys.argv[1]).resolve()
source = (binary.parents[1] / "Resources").resolve()
with tempfile.TemporaryDirectory(prefix="EuroTalkIntro-") as directory:
    contents = Path(directory) / "Check.app" / "Contents"
    executable = contents / "MacOS" / "EuroTalk"
    executable.parent.mkdir(parents=True)
    executable.write_bytes(binary.read_bytes())
    executable.chmod(0o700)
    for subfolder, skip in [("", "Original Disc Data"), ("Original Disc Data", "config.txt")]:
        target = contents / "Resources" / subfolder
        target.mkdir()
        for item in (source / subfolder).iterdir():
            if item.name.lower() != skip.lower():
                (target / item.name).symlink_to(item)
    config = target / "Config.txt"
    for value, expected in [(0, "right"), (1, "radial")]:
        config.write_bytes(f"[Defaults]\r\nFancy={value}\r\n".encode())
        log = subprocess.check_output([executable, "--login-transition-test"], text=True, timeout=60)
        if f"Intro reveal {expected} " not in log:
            raise SystemExit(log)
        print(f"Fancy={value}", next(line for line in log.splitlines() if line.startswith("Intro reveal")))
