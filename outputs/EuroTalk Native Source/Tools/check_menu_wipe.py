"""Measure the transition band in the original Words Hard return sequence."""
from pathlib import Path
from PIL import Image

review = Path(__file__).resolve().parents[2] / "WindowsReview"


def capture(number):
    with Image.open(review / f"win-final{number}.png") as shot:
        assert shot.size == (3456, 2168)
        return shot.convert("RGB").crop((704, 378, 2752, 1914)).resize((1024, 768))


game, mixed, menu = map(capture, (6, 7, 9))


def game_fraction(x):
    # Project each mixed column onto the change from menu to game.
    # Exclude animated header and footer controls from the fit.
    cross = energy = 0
    for y in range(130, 610):
        for a, b, c in zip(*(image.getpixel((x, y)) for image in (game, mixed, menu))):
            cross += (a-c)*(b-c)
            energy += (a-c)**2
    return cross / energy if energy else float("nan")


values = [game_fraction(x) for x in range(1024)]
band = [(x, f) for x, f in enumerate(values) if 0.1 < f < 0.9]
x_mean = sum(x for x, _ in band)/len(band)
y_mean = sum(f for _, f in band)/len(band)
slope = sum((x-x_mean)*(f-y_mean) for x, f in band)/sum((x-x_mean)**2 for x, _ in band)
width = -1/slope
left = x_mean - (1-y_mean)*width
print(f"Windows band x={left:.2f} to {left+width:.2f}, width={width:.2f}")
assert values[100] > 0.9 and values[200] < 0.1
assert abs(width-50) < 3
