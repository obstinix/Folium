"""Draws Rubrium's mark and writes every icon size. Needs Pillow.

The mark is a black woodpecker on the spine of a book. Its red head is the
rubric, the red heading in a book of black text, that gave the app its name.
Run from the repository root: python tool/make_icons.py
"""
import json
import os
import re
from PIL import Image, ImageChops, ImageDraw

WHITE, INK, RED = '#FFFFFF', '#151417', '#D92818'
NIGHT_INK, NIGHT_RED = '#F6F4F0', '#FF4B3A'

# On a 108-unit canvas; the safe zone of an adaptive icon is the middle 66.
# Paths hold only M, L, C and Z with absolute points, and overlaps are holes.
MARK = {
    'ink': (
        'M44.29,41.92 L54.15,42.95 C54.46,43.3 54.72,43.66 54.86,44.1 C55.49,46.04 53.76,48.31 52.79,49.84 '
        'C52.43,50.39 52.11,50.97 51.83,51.57 C49.69,56.11 49.96,61.51 52.58,65.8 '
        'C53.24,66.9 54.06,67.87 54.93,68.8 L45.87,76.98 L49.51,80.14 L62.83,72.74 '
        'C70.13,69.43 75.94,63.32 74.78,54.77 C74.61,53.5 74.29,52.24 73.86,51.03 '
        'C73.49,49.97 73.06,48.93 72.75,47.84 C72.18,45.86 71.87,43.81 71.39,41.81 '
        'C70.06,41.59 68.78,41.22 67.61,40.54 C66.9,40.13 66.29,39.61 65.62,39.13 '
        'C64.38,38.25 62.95,37.67 61.43,37.46 C59.56,37.2 57.65,37.5 55.85,38.04 '
        'C55.38,38.18 54.76,38.48 54.31,38.55 C54.12,38.58 53.92,38.55 53.74,38.48 L44.29,41.92 Z '
        'M61.35,40.8 C61.17,42.42 58.73,42.16 58.89,40.56 C59.05,38.96 61.49,39.18 61.35,40.8 Z '
        'M70.03,64.85 L68.55,65.64 C68.04,59.3 64.71,54.67 58.59,52.72 L58.89,51.04 '
        'C65.65,53.03 69.67,57.74 70.03,64.85 Z '
        'M64.51,67.52 L63.03,68.11 C62.66,63.83 61.04,60.21 57.11,58.14 L57.7,56.47 '
        'C62.42,58.43 64.31,62.62 64.51,67.52 Z '
        'M34.22,68.51 L34.22,71.26 L43.1,71.26 L43.1,68.51 L34.22,68.51 Z '
        'M34.22,72.95 L34.22,77.18 C34.24,78.54 35.33,79.63 36.69,79.65 L43.1,79.65 L43.1,72.95 L34.22,72.95 Z '
        'M34.22,37.43 L34.22,40.18 L43.1,40.19 L43.1,37.43 L34.22,37.43 Z '
        'M34.22,41.87 L34.22,66.82 L43.1,66.83 L43.1,41.87 L34.22,41.87 Z '
        'M34.23,35.75 L43.1,35.75 L43.1,28.36 L36.69,28.35 C35.33,28.37 34.24,29.46 34.22,30.81 L34.23,35.75 Z '
    ),
    'red': (
        'M80.1,36.54 C76.84,37.09 73.84,36.54 71.31,34.33 C70.93,33.99 70.59,33.62 70.21,33.29 '
        'C69.46,32.62 68.62,32.05 67.71,31.62 C63.75,29.74 59.13,30.77 56.24,34.04 '
        'C55.33,35.07 54.66,36.25 54.15,37.52 C57.89,36.15 61.89,35.67 65.47,37.8 '
        'C66.6,38.47 67.55,39.4 68.76,39.97 C73.08,42.02 77.47,40.35 80.1,36.54 Z '
    ),
}

# For icons under 50 pixels: one feather, fewer lines on the spine, a larger eye.
SMALL = {
    'ink': (
        'M44.29,41.92 L54.15,42.95 C54.46,43.3 54.72,43.66 54.86,44.1 C55.49,46.04 53.76,48.31 52.79,49.84 '
        'C52.43,50.39 52.11,50.97 51.83,51.57 C49.69,56.11 49.96,61.51 52.58,65.8 '
        'C53.24,66.9 54.06,67.87 54.93,68.8 L45.87,76.98 L49.51,80.14 L62.83,72.74 '
        'C70.31,69.35 76.14,63.05 74.72,54.32 C74.53,53.2 74.24,52.1 73.86,51.03 '
        'C73.52,50.06 73.12,49.11 72.83,48.11 C72.26,46.19 71.94,44.21 71.49,42.27 '
        'C71.21,42.2 70.91,42.19 70.62,42.13 C69.67,41.94 68.77,41.62 67.9,41.2 '
        'C67.03,40.77 66.3,40.18 65.53,39.61 C64.21,38.64 62.67,38.02 61.03,37.86 '
        'C59.26,37.68 57.48,38 55.79,38.53 C55.29,38.68 54.76,38.98 54.23,39 C53.86,39.02 53.49,38.9 53.22,38.67 '
        'L44.29,41.92 Z '
        'M61.99,41.06 C61.72,43.45 58.12,43.07 58.35,40.7 C58.59,38.33 62.19,38.66 61.99,41.06 Z '
        'M69.74,66.33 L67.07,67.61 C66.74,61.27 64.03,56.81 58.1,54.3 L58.59,51.53 '
        'C65.81,53.77 69.48,58.83 69.74,66.33 Z '
        'M34.22,67.81 L43.1,67.81 L43.1,40.49 L34.23,40.48 L34.22,67.81 Z '
        'M34.22,70.09 L34.22,77.18 C34.24,78.54 35.33,79.63 36.69,79.65 L43.1,79.65 L43.1,70.09 L34.22,70.09 Z '
        'M34.23,38.22 L43.1,38.22 L43.1,28.36 L36.69,28.35 C35.33,28.37 34.24,29.46 34.22,30.81 L34.23,38.22 Z '
    ),
    'red': MARK['red'],
}


def outlines(path, steps=24):
    """The rings of a path as lists of points."""
    rings = []
    for kind, numbers in re.findall(r'([MLCZ])([^MLCZ]*)', path):
        v = [float(n) for n in re.findall(r'-?[\d.]+', numbers)]
        p = list(zip(v[::2], v[1::2]))
        if kind == 'M':
            rings.append(p)
        elif kind == 'L':
            rings[-1] += p
        elif kind == 'C':
            a, (b, c, d) = rings[-1][-1], p
            for i in range(1, steps + 1):
                t = i / steps
                s = 1 - t
                rings[-1].append(tuple(s**3 * a[k] + 3 * s * s * t * b[k] + 3 * s * t * t * c[k] + t**3 * d[k] for k in (0, 1)))
    return rings


def draw(size, background, crop=108.0, corner=None, ink=INK, red=RED):
    """[crop] is how much of the canvas shows; smaller makes the mark larger."""
    if size < 50:
        crop = min(crop, 72)
    big = size * 8
    scale, shift = big / crop, (108 - crop) / 2
    image = Image.new('RGBA', (big, big), (0, 0, 0, 0))
    if background:
        pen = ImageDraw.Draw(image)
        pen.rounded_rectangle((0, 0, big - 1, big - 1), radius=big * (corner or 0), fill=background)
    for path, color in zip((SMALL if size < 50 else MARK).values(), (ink, red)):
        mask = Image.new('1', (big, big))
        for ring in outlines(path):
            part = Image.new('1', (big, big))
            ImageDraw.Draw(part).polygon([((x - shift) * scale, (y - shift) * scale) for x, y in ring], fill=1)
            mask = ImageChops.logical_xor(mask, part)
        image.paste(color, mask=mask)
    # Averages without darkening the edges where the image is see-through.
    return image.convert('RGBa').resize((size, size), Image.BOX).convert('RGBA')


def save(image, path, opaque=False):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    (image.convert('RGB') if opaque else image).save(path)
    print(path)


res = 'android/app/src/main/res'
for name, size in {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192}.items():
    save(draw(size, WHITE, crop=76, corner=0.2), f'{res}/mipmap-{name}/ic_launcher.png')

vector = '''<!-- Written by tool/make_icons.py. -->
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp"
    android:height="108dp"
    android:viewportWidth="108"
    android:viewportHeight="108">
    <path
        android:fillColor="{ink}"
        android:fillType="evenOdd"
        android:pathData="{ink_path}" />
    <path
        android:fillColor="{red}"
        android:pathData="{red_path}" />
</vector>
'''
for name, ink, red in (('ic_mark', INK, RED), ('ic_mark_launch', '@color/launch_ink', '@color/launch_red')):
    with open(f'{res}/drawable/{name}.xml', 'w', newline='\n') as f:
        f.write(vector.format(ink=ink, red=red, ink_path=MARK['ink'].strip(), red_path=MARK['red'].strip()))

icons = 'ios/Runner/Assets.xcassets/AppIcon.appiconset'
with open(f'{icons}/Contents.json') as f:
    wanted = {i['filename']: round(float(i['size'].split('x')[0]) * int(i['scale'][0])) for i in json.load(f)['images'] if 'filename' in i}
for name, size in wanted.items():
    save(draw(size, WHITE, crop=80), f'{icons}/{name}', opaque=True)

for scale, suffix in ((1, ''), (2, '@2x'), (3, '@3x')):
    for dark, ink, red in (('', INK, RED), ('Dark', NIGHT_INK, NIGHT_RED)):
        save(draw(120 * scale, None, crop=80, ink=ink, red=red), f'ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage{dark}{suffix}.png')

save(draw(512, WHITE, crop=80, corner=0.22), 'docs/images/icon.png')
