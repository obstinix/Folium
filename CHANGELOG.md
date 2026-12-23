# Changelog

Versions follow [Semantic Versioning](https://semver.org). The number after `+` in `pubspec.yaml` is the store build number and goes up with every upload.

## 1.0.0 – unreleased

The first version of Rubrium. Until December 2026 the project was called Folium. Before that, the repository held an unused Flutter template called Thanos; nothing of it remains.

### Library
- Import from the system file picker, "open with" and sharing, one or many files at a time.
- Formats: PDF, EPUB, MOBI, AZW, AZW3, DjVu, FB2, CBZ, CBR, XPS, OXPS, PostScript (with EPS) and RTF. Files are recognised by content, not by name.
- Covers, titles and authors read from the files, and editable.
- Shelves, favourites, search, sorting, format filters and duplicate detection.

### Reader
- Pages or continuous scrolling, contents, links, search, bookmarks, highlights and notes.
- Thirteen page colours and one of your own, some with a second ink for headings and links, typefaces, sizes, spacing, margins and brightness. They also apply to books that fix their own font sizes.
- Justified text splits words at the end of a line, in the language the book names.
- Pages turn with TalkBack's own gestures, and it goes on reading on the new page.
- Reading aloud with the voices on the device, and looking words up in an installed dictionary app.
- The place in a book survives changes of text size, screen and app version.

### Conversion
- Any supported format to PDF, in batches, with progress, cancelling, history and an optional folder for copies.
- Unfinished files are never kept, and interrupted conversions can be started again.

### Known limits
- What each format can and cannot do is in [docs/formats.md](docs/formats.md).
- Reading aloud pauses when Android puts the app to sleep under other apps.
- Text cannot be selected across pages.
- A screen reader reads a page as a whole. Links inside the page cannot be reached one by one; the contents and the notes can.
- There is no backup or transfer of the library yet. Android's cloud backup is switched off, because the files are large and private.
