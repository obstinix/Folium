#!/bin/sh
# Gathers one document of every format for integration_test in the folder $1.
# Needs the engine's sources, which its first build downloads.
set -e
root=$(cd "$(dirname "$0")/../.." && pwd)
sources="$root/packages/rubrium_engine/native/.sources"
mkdir -p "$1"
cp "$root"/test/samples/sample.* "$1/"
cp "$sources/libmobi-0.12/tests/samples/sample-unicode-huffdic.mobi" "$1/sample.mobi"
cp "$sources/libmobi-0.12/tests/samples/sample-ncx.mobi" "$1/sample.azw3"
cp "$sources/djvulibre-3.5.30/doc/lizard2002.djvu" "$1/sample.djvu"
printf '%%PDF-1.4\n1 0 obj<</Type/Catalog/Pages 2 0 R>>endobj\n2 0 obj<</Type/Pages/Kids[3 0 R]/Count 1>>endobj\n3 0 obj<</Type/Page/Parent 2 0 R/MediaBox[0 0 300 400]>>endobj\ntrailer<</Root 1 0 R>>\n' > "$1/sample.pdf"
