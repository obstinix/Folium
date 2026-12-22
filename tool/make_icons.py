"""Draws Folium's mark and writes every icon size. Needs Pillow.

The mark is an F: a bookmark ribbon for the stem and two leaves for the arms.
Run from the repository root: python tool/make_icons.py
"""
import json
import os
from PIL import Image, ImageDraw

GREEN, PAPER = (27, 88, 67), (244, 246, 243)

# On a 108-unit canvas; the safe zone of an adaptive icon is the middle 66.
SHAPES = [
    [(37, 31), (50, 31), (50, 79), (43.5, 71.5), (37, 79)],
    [(53, 31), (74, 31), (74, 43), (53, 43)],
    [(53, 48), (67, 48), (67, 60), (53, 60)],
]


def draw(size, background, crop=108.0, corner=None, mark=PAPER):
    """[crop] is how much of the canvas shows; smaller makes the mark larger."""
    big = size * 4
    image = Image.new('RGBA', (big, big), (0, 0, 0, 0))
    pen = ImageDraw.Draw(image)
    if background:
        if corner is None:
            pen.rectangle((0, 0, big, big), fill=background)
        else:
            pen.rounded_rectangle((0, 0, big - 1, big - 1), radius=big * corner, fill=background)
    scale, shift = big / crop, (108 - crop) / 2
    for shape in SHAPES:
        pen.polygon([((x - shift) * scale, (y - shift) * scale) for x, y in shape], fill=mark)
    return image.resize((size, size), Image.LANCZOS)


def save(image, path, opaque=False):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    (image.convert('RGB') if opaque else image).save(path)
    print(path)


res = 'android/app/src/main/res'
for name, size in {'mdpi': 48, 'hdpi': 72, 'xhdpi': 96, 'xxhdpi': 144, 'xxxhdpi': 192}.items():
    save(draw(size, GREEN, crop=76, corner=0.2), f'{res}/mipmap-{name}/ic_launcher.png')

path = ' '.join('M' + ' L'.join(f'{x},{y}' for x, y in s) + ' Z' for s in SHAPES)
vector = '''<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp"
    android:height="108dp"
    android:viewportWidth="108"
    android:viewportHeight="108">
    <path
        android:fillColor="{color}"
        android:pathData="{path}" />
</vector>
'''
for name, color in {'ic_mark': '#F4F6F3', 'ic_mark_launch': '@color/launch_mark'}.items():
    with open(f'{res}/drawable/{name}.xml', 'w', newline='\n') as f:
        f.write(vector.format(color=color, path=path))

icons = 'ios/Runner/Assets.xcassets/AppIcon.appiconset'
with open(f'{icons}/Contents.json') as f:
    wanted = {i['filename']: round(float(i['size'].split('x')[0]) * int(i['scale'][0])) for i in json.load(f)['images'] if 'filename' in i}
for name, size in wanted.items():
    save(draw(size, GREEN, crop=80), f'{icons}/{name}', opaque=True)

for scale, suffix in ((1, ''), (2, '@2x'), (3, '@3x')):
    for dark, color in (('', GREEN), ('Dark', (138, 201, 174))):
        save(draw(120 * scale, None, crop=80, mark=color), f'ios/Runner/Assets.xcassets/LaunchImage.imageset/LaunchImage{dark}{suffix}.png')

save(draw(512, GREEN, crop=80, corner=0.22), 'docs/images/icon.png')
