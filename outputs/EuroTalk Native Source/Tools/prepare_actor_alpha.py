"""Remove only boundary-connected white movie matte from original actor frames.

The source RGB pixels are retained, including enclosed white clothing/highlights.
No generated/replacement performer artwork is used.
"""
from pathlib import Path
import argparse
from PIL import Image, ImageOps, ImageDraw, ImageFilter
from PIL.PngImagePlugin import PngInfo

MATTE_VERSION = "boundary-neutral-170-close7-v2"


def prepare_frame(path):
    with Image.open(path) as original:
        collar = path.parent.name == "m2" and original.size == (240, 284)
        presenter = path.parent.name in ("m2", "f2")
        version = MATTE_VERSION + ("-pc-v4" if presenter else "")
        if original.info.get("eurotalk_actor_matte") == version:
            return False
        image = original.convert("RGBA")
    candidate = Image.new("L", image.size)
    # WMV chroma blocks tint the bright studio backdrop near hair.
    candidate.putdata([
        255 if min(r, g, b) >= 170 and max(r, g, b)-min(r, g, b) <= (44 if presenter and min(r, g, b) >= 205 else 25) else 0
        for r, g, b, _ in image.getdata()
    ])
    if collar:
        # male2.mov: the white shirt touches the studio backdrop on the
        # left. Follow the neck as it moves, bridging to the dark sweater
        # before the flood fill so the original shirt pixels stay opaque.
        neck = candidate.crop((65, 108, 144, 109))
        left = 65 + ImageOps.invert(neck).getbbox()[0]
        ImageDraw.Draw(candidate).polygon([
            (left + 2, 108), (left - 6, 112), (left - 11, 122),
            (left - 11, 140), (125, 140), (125, 119), (119, 108)
        ], fill=0)
    connected = ImageOps.expand(candidate, border=1, fill=255)
    ImageDraw.floodfill(connected, (0, 0), 128)
    connected = connected.crop((1, 1, image.width+1, image.height+1))
    alpha = connected.point(lambda value: 0 if value == 128 else 255)
    # Close narrow gaps between skin and dark clothing so the white collar
    # stays with the performer instead of becoming a hole in the silhouette.
    alpha = alpha.filter(ImageFilter.MaxFilter(7)).filter(ImageFilter.MinFilter(7))
    if alpha.getextrema() != (0, 255):
        raise ValueError(f"Actor matte must preserve both foreground and transparent background: {path}")
    if collar and alpha.crop((76, 120, 125, 138)).getextrema() != (255, 255):
        raise ValueError(f"Transparent gap in male2 shirt: {path}")
    image.putalpha(alpha)
    metadata = PngInfo()
    metadata.add_text("eurotalk_actor_matte", version)
    image.save(path, pnginfo=metadata)
    return True


def prepare_folder(resources):
    counts = {}
    for actor in ("m1", "m2", "f1", "f2"):
        frames = sorted((resources/"video"/actor).glob("[0-9][0-9][0-9][0-9].png"))
        counts[actor] = sum(prepare_frame(path) for path in frames)
    for voice in ("m", "f"):
        fallback = resources/(voice+"-actor.png")
        if fallback.exists():
            prepare_frame(fallback)
    return counts


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--resources", type=Path, default=Path(__file__).resolve().parents[1]/"Resources")
    args = parser.parse_args()
    print("Original actor frames with transparent outer matte:", prepare_folder(args.resources))
