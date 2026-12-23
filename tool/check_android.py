"""Checks finished Android packages. Run from the repository root:

    python tool/check_android.py build/app/outputs/flutter-apk/*-release.apk build/app/outputs/bundle/release/app-release.aab

It reads the files themselves, not the build scripts:
- every native library is laid out for memory pages of 16 KB
- libraries stored in an APK start on a 16 KB boundary, and a bundle asks for that
- each processor type has the same libraries
- an APK asks for no permissions, is not debuggable, and has the pinned API levels
"""
import glob
import os
import re
import struct
import subprocess
import sys
import zipfile

PAGE = 16384
MIN_API, TARGET_API, APP = '24', '36', 'io.github.obstinix.rubrium'
# AndroidX declares this one for the app itself. It gives access to nothing.
ALLOWED = {f'{APP}.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION'}


def segments(elf):
    """Alignment, offset and address of each part that is loaded into memory."""
    wide = elf[4] == 2
    offset, = struct.unpack_from('<Q' if wide else '<I', elf, 32 if wide else 28)
    size, count = struct.unpack_from('<HH', elf, 54 if wide else 42)
    for i in range(count):
        at = offset + i * size
        if struct.unpack_from('<I', elf, at)[0] != 1:
            continue
        if wide:
            start, address = struct.unpack_from('<QQ', elf, at + 8)
            align, = struct.unpack_from('<Q', elf, at + 48)
        else:
            start, address = struct.unpack_from('<II', elf, at + 4)
            align, = struct.unpack_from('<I', elf, at + 28)
        yield align, start, address


def fields(data):
    """The fields of a protocol buffer message: number and value."""
    i = 0

    def number():
        nonlocal i
        value = shift = 0
        while True:
            byte = data[i]
            i += 1
            value |= (byte & 127) << shift
            shift += 7
            if byte < 128:
                return value

    while i < len(data):
        key = number()
        kind = key & 7
        if kind == 0:
            yield key >> 3, number()
        elif kind == 2:
            length = number()
            yield key >> 3, data[i:i + length]
            i += length
        else:
            i += 8 if kind == 1 else 4


def bundle_alignment(config):
    """BundleConfig.optimizations.uncompress_native_libraries.alignment; 2 means 16 KB."""
    values = [config]
    for step in (2, 2, 2):
        values = [v for message in values for n, v in fields(message) if n == step]
    return values[-1] if values else 0


def aapt2():
    sdk = os.environ.get('ANDROID_HOME') or os.environ.get('ANDROID_SDK_ROOT') or ''
    found = sorted(glob.glob(os.path.join(sdk, 'build-tools', '*', 'aapt2*')))
    return found[-1] if found else None


def check(path):
    problems = []
    raw = open(path, 'rb')
    package = zipfile.ZipFile(raw)
    libraries = {}
    for entry in package.infolist():
        match = re.search(r'(?:^|/)lib/([^/]+)/([^/]+\.so)$', entry.filename)
        if not match:
            continue
        libraries.setdefault(match[1], set()).add(match[2])
        loaded = list(segments(package.read(entry)))
        worst = min((align for align, _, _ in loaded), default=0)
        if worst < PAGE or any((start - address) % PAGE for _, start, address in loaded):
            problems.append(f'{entry.filename}: laid out for pages of {worst} bytes')
        if path.endswith('.apk') and entry.compress_type == zipfile.ZIP_STORED:
            raw.seek(entry.header_offset + 26)
            name, extra = struct.unpack('<HH', raw.read(4))
            if (entry.header_offset + 30 + name + extra) % PAGE:
                problems.append(f'{entry.filename}: not on a 16 KB boundary in the package')
    if not libraries:
        problems.append('no native libraries found')
    if len({frozenset(names) for names in libraries.values()}) > 1:
        problems.append(f'processor types differ: {({abi: sorted(names) for abi, names in libraries.items()})}')
    if path.endswith('.aab'):
        if bundle_alignment(package.read('BundleConfig.pb')) != 2:
            problems.append('the bundle does not ask for 16 KB alignment')
    else:
        tool = aapt2()
        if tool is None:
            problems.append('aapt2 not found; set ANDROID_HOME')
        else:
            info = subprocess.run([tool, 'dump', 'badging', path], capture_output=True, encoding='utf8', check=True).stdout
            asked = set(re.findall(r"uses-permission[^:]*: name='([^']+)'", info)) - ALLOWED
            if asked:
                problems.append(f'asks for permissions: {", ".join(sorted(asked))}')
            if 'application-debuggable' in info:
                problems.append('is debuggable')
            for what, pattern, expected in (
                ('application ID', r"^package: name='([^']+)'", APP),
                ('minimum API', r"^(?:minSdk|sdk)Version:'(\d+)'", MIN_API),
                ('target API', r"^targetSdkVersion:'(\d+)'", TARGET_API),
            ):
                match = re.search(pattern, info, re.M)
                if not match or match[1] != expected:
                    problems.append(f'{what} is {match and match[1]}, not {expected}')
    print(f'{"FAIL" if problems else "PASS"}  {os.path.basename(path)}: ' + ', '.join(f'{abi} {len(names)} libraries' for abi, names in sorted(libraries.items())))
    for problem in problems:
        print(f'      {problem}')
    return not problems


if __name__ == '__main__':
    files = [file for argument in sys.argv[1:] for file in (glob.glob(argument) or [argument])]
    if not files:
        sys.exit(__doc__)
    sys.exit(0 if all([check(file) for file in files]) else 1)
