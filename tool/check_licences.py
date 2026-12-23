"""Checks that everything in the Android app has a licence that is known to go
with the AGPL. Run from the repository root after `flutter pub get`:

    python tool/check_licences.py <file with the output of Gradle's dependency report>

A new package with other terms, or an Android library from a new source, makes it
fail. Then read the licence, and add the package here, to docs/licensing.md and,
for an Android library, to assets/licences/android.txt.
"""
import json
import os
import re
import sys
import urllib.parse

# Words that only occur in the licence in question.
KNOWN = {
    'MIT': r'Permission is hereby granted, free of charge',
    'BSD': r'Redistributions? (?:and use )?in source and binary forms|Redistribution and use in source and binary forms',
    'Apache-2.0': r'Apache License\s+Version 2\.0',
}
OTHER = {
    'dbus': 'MPL-2.0, only used on Linux',
    'rubrium_engine': 'part of Rubrium',
}
# All under Apache-2.0, read from their metadata on 23 December 2026. Flutter's own are BSD.
ANDROID = ('androidx.', 'org.jetbrains', 'com.google.guava:listenablefuture', 'org.jspecify:', 'com.getkeepsafe.relinker:', 'io.flutter:')


def main():
    packages = {p['name']: p for p in json.load(open('.dart_tool/package_config.json', encoding='utf8'))['packages']}
    needs = {p['name']: p.get('dependencies', []) for p in json.load(open('.dart_tool/package_graph.json', encoding='utf8'))['packages']}
    base = 'file:///' + os.path.abspath('.dart_tool').replace(os.sep, '/').lstrip('/') + '/'
    used, waiting = set(), list(needs['rubrium'])
    while waiting:
        name = waiting.pop()
        if name not in used:
            used.add(name)
            waiting += needs.get(name, [])

    problems, count = [], {}
    for name in sorted(used):
        if name in OTHER:
            continue
        path = urllib.parse.unquote(urllib.parse.urlparse(urllib.parse.urljoin(base, packages[name]['rootUri'])).path)
        folder = path.lstrip('/') if os.name == 'nt' else path
        text = None
        # Packages inside the Flutter SDK share the licence at its root.
        while text is None and len(folder) > 3:
            file = next((os.path.join(folder, f) for f in ('LICENSE', 'LICENSE.md', 'LICENSE.txt') if os.path.exists(os.path.join(folder, f))), None)
            text = open(file, encoding='utf8', errors='replace').read() if file else None
            folder = os.path.dirname(folder.rstrip('/\\'))
        kind = next((k for k, words in KNOWN.items() if text and re.search(words, text)), None)
        if kind:
            count[kind] = count.get(kind, 0) + 1
        else:
            problems.append(f'{name}: unknown licence')
    print(f'{len(used)} Dart packages: ' + ', '.join(f'{n} {k}' for k, n in sorted(count.items())) + ''.join(f', {n} ({why})' for n, why in OTHER.items() if n in used))

    libraries = sorted(set(re.findall(r'--- ([\w.-]+:[\w.-]+)', open(sys.argv[1], encoding='utf8').read())))
    if len(libraries) < 20:
        problems.append('the dependency report lists too few libraries')
    problems += [f'{library}: not among the known Android libraries' for library in libraries if not library.startswith(ANDROID)]
    print(f'{len(libraries)} Android libraries')
    print('\n'.join(f'FAIL  {p}' for p in problems) or 'PASS  every licence is known')
    sys.exit(bool(problems))


main()
