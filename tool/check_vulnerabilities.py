"""Asks osv.dev about known vulnerabilities. Run from the repository root:

    python tool/check_vulnerabilities.py [file with the output of Gradle's dependency report]

It covers the Dart packages in pubspec.lock and, with the report, the Android
libraries. The C libraries are not in that database under their release names:
for each of them this script only checks that REVIEWED names the version in use,
so an update cannot be made without looking at the advisories again.
"""
import json
import re
import sys
import urllib.request

# Component: version, and what was found on 23 December 2026 in the sources named in docs/android-release.md.
REVIEWED = {
    'mupdf': '1.28.7',  # published ones are fixed; its JavaScript engine is not built
    'djvulibre': '3.5.30',  # corrected in native/cmake/djvulibre_corrections.cmake
    'libmobi': '0.12',  # none since 0.11
    'libarchive': '3.8.12',  # published ones are fixed
    'ghostscript': '10.08.1',  # published ones are fixed in 10.08.0
}


def ask(packages, ecosystem):
    queries = [{'package': {'ecosystem': ecosystem, 'name': name}, 'version': version} for name, version in packages]
    request = urllib.request.Request('https://api.osv.dev/v1/querybatch', json.dumps({'queries': queries}).encode(), {'Content-Type': 'application/json'})
    with urllib.request.urlopen(request, timeout=60) as reply:
        results = json.load(reply)['results']
    return [f'{name} {version}: {", ".join(v["id"] for v in result["vulns"])}' for (name, version), result in zip(packages, results) if result.get('vulns')]


def main():
    lock = open('pubspec.lock', encoding='utf8').read()
    dart = re.findall(r'^  ([a-z0-9_]+):\n(?:    .*\n)*?    source: hosted\n    version: "([^"]+)"', lock, re.M)
    # An old package with a known advisory shows that the question is understood.
    if not ask([('http', '0.13.2')], 'Pub'):
        sys.exit('FAIL  osv.dev did not report an advisory that is known to exist')
    found = ask(dart, 'Pub')
    print(f'{len(dart)} Dart packages checked')

    if len(sys.argv) > 1:
        report = open(sys.argv[1], encoding='utf8').read()
        android = sorted({(f'{group}:{name}', new or old) for group, name, old, new in re.findall(r'--- ([\w.-]+):([\w.-]+)(?::([\w.-]+))?(?: -> ([\w.-]+))?', report) if (new or old) and group != 'io.flutter'})
        if len(android) < 20:
            sys.exit('FAIL  the dependency report lists too few libraries')
        found += ask(android, 'Maven')
        print(f'{len(android)} Android libraries checked')

    build = open('packages/rubrium_engine/native/CMakeLists.txt', encoding='utf8').read() + open('packages/rubrium_engine/native/cmake/ghostscript.cmake', encoding='utf8').read()
    for name, folder in re.findall(r'rubrium_fetch\((\w+) "[^"]+"\s+\w+ (\S+) ', build):
        version = re.search(r'-(\d[\d.]*\d)', folder).group(1)
        if REVIEWED.get(name) != version:
            found.append(f'{name} {version}: not reviewed; look for advisories, then change REVIEWED in {sys.argv[0]}')
        else:
            print(f'{name} {version} reviewed')

    print('\n'.join(f'FAIL  {f}' for f in found) or 'PASS  no known vulnerabilities')
    sys.exit(bool(found))


main()
