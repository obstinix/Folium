"""Downloads the public-domain books the tests read into test/samples.

Project Gutenberg asks for few automated requests: run this once. GitHub's checks
keep the books in a cache.
"""
import pathlib, urllib.request

target = pathlib.Path(__file__).resolve().parents[2] / 'test' / 'samples'
for name, source in {
    'alice.epub': '11.epub3.images',
    'alice.azw3': '11.kf8.images',
    'alice.mobi': '11.kindle.images',
    'moby.epub': '2701.epub3.images',
}.items():
    path = target / name
    if not path.exists():
        print('Downloading', name)
        request = urllib.request.Request(f'https://www.gutenberg.org/ebooks/{source}', headers={'User-Agent': 'Mozilla/5.0'})
        path.write_bytes(urllib.request.urlopen(request).read())
